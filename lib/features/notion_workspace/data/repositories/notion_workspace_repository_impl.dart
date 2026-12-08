import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/notion_page.dart';
import '../../domain/entities/notion_block.dart';
import '../../domain/entities/notion_import_result.dart';
import '../../domain/repositories/notion_workspace_repository.dart';
import '../models/notion_page_model.dart';
import '../services/notion_importer_service.dart';

class NotionWorkspaceRepositoryImpl implements NotionWorkspaceRepository {
  final FirebaseFirestore? _customFirestore;
  final FirebaseAuth? _customAuth;
  final NotionImporterService _importerService;

  // Memoria local reactiva para offline-first y modo invitado
  final List<NotionPage> _localPages = [];
  final StreamController<List<NotionPage>> _localStreamController =
      StreamController<List<NotionPage>>.broadcast();

  NotionWorkspaceRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    NotionImporterService? importerService,
  })  : _customFirestore = firestore,
        _customAuth = auth,
        _importerService = importerService ?? NotionImporterService();

  FirebaseFirestore get _firestore => _customFirestore ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;

  String get _currentUserId {
    try {
      return _auth.currentUser?.uid ?? 'guest_user';
    } catch (_) {
      return 'guest_user';
    }
  }

  CollectionReference get _pagesCollection =>
      _firestore.collection('users').doc(_currentUserId).collection('notion_pages');

  @override
  Stream<List<NotionPage>> getPages() {
    if (_currentUserId == 'guest_user' || _customFirestore != null) {
      // Modo local/pruebas: emitir estado actual inmediatamente a nuevos oyentes
      scheduleMicrotask(() {
        if (!_localStreamController.isClosed) {
          _localStreamController.add(List.unmodifiable(_localPages));
        }
      });
      return _localStreamController.stream;
    }

    try {
      return _pagesCollection
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        final pages = snapshot.docs
            .map((doc) => NotionPageModel.fromFirestore(doc))
            .toList();

        // Actualizar caché local
        _localPages.clear();
        _localPages.addAll(pages);

        return List<NotionPage>.unmodifiable(pages);
      });
    } catch (_) {
      return _localStreamController.stream;
    }
  }

  @override
  Future<void> savePage(NotionPage page) async {
    final idx = _localPages.indexWhere((p) => p.id == page.id);
    final updatedPage = page.copyWith(
      userId: _currentUserId,
      updatedAt: DateTime.now(),
    );

    if (idx >= 0) {
      _localPages[idx] = updatedPage;
    } else {
      _localPages.insert(0, updatedPage);
    }
    _localStreamController.add(List.unmodifiable(_localPages));

    // Persistir en Firestore si el usuario está autenticado
    if (_currentUserId != 'guest_user' && _customFirestore == null) {
      try {
        final model = NotionPageModel.fromEntity(updatedPage);
        await _pagesCollection.doc(page.id).set(model.toFirestore());
      } catch (_) {}
    }
  }

  @override
  Future<void> deletePage(String pageId) async {
    _localPages.removeWhere((p) => p.id == pageId);
    _localStreamController.add(List.unmodifiable(_localPages));

    if (_currentUserId != 'guest_user' && _customFirestore == null) {
      try {
        await _pagesCollection.doc(pageId).delete();
      } catch (_) {}
    }
  }

  @override
  Future<void> toggleBlockCheck(String pageId, String blockId, bool isChecked) async {
    final pageIdx = _localPages.indexWhere((p) => p.id == pageId);
    if (pageIdx < 0) return;

    final targetPage = _localPages[pageIdx];
    final updatedBlocks = targetPage.blocks.map((b) {
      if (b.id == blockId) {
        return b.copyWith(isChecked: isChecked);
      }
      return b;
    }).toList();

    final updatedPage = targetPage.copyWith(
      blocks: updatedBlocks,
      updatedAt: DateTime.now(),
    );

    _localPages[pageIdx] = updatedPage;
    _localStreamController.add(List.unmodifiable(_localPages));

    if (_currentUserId != 'guest_user' && _customFirestore == null) {
      try {
        final model = NotionPageModel.fromEntity(updatedPage);
        await _pagesCollection.doc(pageId).update(model.toFirestore());
      } catch (_) {}
    }
  }

  @override
  Future<void> addBlock(String pageId, NotionBlock block) async {
    final pageIdx = _localPages.indexWhere((p) => p.id == pageId);
    if (pageIdx < 0) return;

    final targetPage = _localPages[pageIdx];
    final updatedBlocks = List<NotionBlock>.from(targetPage.blocks)..add(block);
    await savePage(targetPage.copyWith(blocks: updatedBlocks));
  }

  @override
  Future<void> removeBlock(String pageId, String blockId) async {
    final pageIdx = _localPages.indexWhere((p) => p.id == pageId);
    if (pageIdx < 0) return;

    final targetPage = _localPages[pageIdx];
    final updatedBlocks = targetPage.blocks.where((b) => b.id != blockId).toList();
    await savePage(targetPage.copyWith(blocks: updatedBlocks));
  }

  @override
  Future<NotionImportResult> importNotionContent({
    required String rawContent,
    required String fileName,
    String? customTitle,
  }) async {
    final result = _importerService.parseContent(
      rawContent: rawContent,
      fileName: fileName,
      userId: _currentUserId,
      customTitle: customTitle,
    );

    if (result.isSuccess) {
      for (final p in result.importedPages) {
        await savePage(p);
      }
    }

    return result;
  }
}
