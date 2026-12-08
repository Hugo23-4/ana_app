import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/notion_page.dart';
import '../../domain/entities/notion_block.dart';
import '../../domain/entities/notion_import_result.dart';
import '../../domain/repositories/notion_workspace_repository.dart';
import '../../../integrations/data/services/notion_integration_service.dart';

class NotionWorkspaceNotifier extends ChangeNotifier {
  final NotionWorkspaceRepository _repository;
  final NotionIntegrationService _notionApiService;

  List<NotionPage> _pages = [];
  bool _isLoading = true;
  StreamSubscription? _pagesSub;

  // Estado de exportación / sincronización con Notion oficial
  bool _isExporting = false;
  String? _lastExportStatus;

  List<NotionPage> get pages => List.unmodifiable(_pages);
  bool get isLoading => _isLoading;
  bool get isExporting => _isExporting;
  String? get lastExportStatus => _lastExportStatus;

  NotionWorkspaceNotifier({
    required NotionWorkspaceRepository repository,
    NotionIntegrationService? notionApiService,
  })  : _repository = repository,
        _notionApiService = notionApiService ?? NotionIntegrationService() {
    _init();
  }

  void _init() {
    _pagesSub?.cancel();
    _pagesSub = _repository.getPages().listen((list) {
      _pages = List<NotionPage>.from(list);
      _isLoading = false;
      notifyListeners();
    }, onError: (_) {
      _isLoading = false;
      notifyListeners();
    });
  }

  /// Crea una nueva página vacía o con plantilla
  Future<NotionPage> createPage({
    String title = 'Página sin título',
    String iconEmoji = '📄',
    String? coverColorHex,
    List<NotionBlock>? initialBlocks,
  }) async {
    final newPage = NotionPage(
      id: 'page_${DateTime.now().millisecondsSinceEpoch}',
      userId: '',
      title: title,
      iconEmoji: iconEmoji,
      coverColorHex: coverColorHex,
      blocks: initialBlocks ?? [
        NotionBlock(
          id: 'blk_${DateTime.now().millisecondsSinceEpoch}',
          type: NotionBlockType.paragraph,
          content: '',
        ),
      ],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _repository.savePage(newPage);
    if (!_pages.any((p) => p.id == newPage.id)) {
      _pages = [newPage, ..._pages];
      notifyListeners();
    }
    return newPage;
  }

  /// Actualiza los metadatos o bloques de una página
  Future<void> updatePage(NotionPage page) async {
    final idx = _pages.indexWhere((p) => p.id == page.id);
    if (idx >= 0) {
      _pages[idx] = page;
      notifyListeners();
    }
    await _repository.savePage(page);
  }

  /// Elimina una página
  Future<void> deletePage(String pageId) async {
    _pages.removeWhere((p) => p.id == pageId);
    notifyListeners();
    await _repository.deletePage(pageId);
  }

  /// Alterna el checkbox de una tarea en tiempo real
  Future<void> toggleBlockCheck(String pageId, String blockId, bool isChecked) async {
    final pageIdx = _pages.indexWhere((p) => p.id == pageId);
    if (pageIdx >= 0) {
      final target = _pages[pageIdx];
      final updatedBlocks = target.blocks.map((b) {
        if (b.id == blockId) return b.copyWith(isChecked: isChecked);
        return b;
      }).toList();
      _pages[pageIdx] = target.copyWith(blocks: updatedBlocks);
      notifyListeners();
    }
    await _repository.toggleBlockCheck(pageId, blockId, isChecked);
  }

  /// Añade un bloque al final de una página
  Future<void> addBlock(String pageId, NotionBlock block) async {
    final pageIdx = _pages.indexWhere((p) => p.id == pageId);
    if (pageIdx >= 0) {
      final target = _pages[pageIdx];
      _pages[pageIdx] = target.copyWith(blocks: [...target.blocks, block]);
      notifyListeners();
    }
    await _repository.addBlock(pageId, block);
  }

  /// Elimina un bloque
  Future<void> removeBlock(String pageId, String blockId) async {
    final pageIdx = _pages.indexWhere((p) => p.id == pageId);
    if (pageIdx >= 0) {
      final target = _pages[pageIdx];
      _pages[pageIdx] = target.copyWith(
        blocks: target.blocks.where((b) => b.id != blockId).toList(),
      );
      notifyListeners();
    }
    await _repository.removeBlock(pageId, blockId);
  }

  /// Importa contenido de Notion desde texto o archivo
  Future<NotionImportResult> importContent({
    required String rawContent,
    required String fileName,
    String? customTitle,
  }) async {
    return _repository.importNotionContent(
      rawContent: rawContent,
      fileName: fileName,
      customTitle: customTitle,
    );
  }

  /// Exporta una página nativa al Notion oficial conectado vía API
  Future<bool> exportPageToRemoteNotion(NotionPage page) async {
    _isExporting = true;
    _lastExportStatus = 'Exportando "${page.title}" a Notion...';
    notifyListeners();

    try {
      final tasks = page.blocks
          .where((b) => b.type == NotionBlockType.todo)
          .map((b) => b.content)
          .toList();

      final notes = page.blocks
          .where((b) => b.type != NotionBlockType.todo)
          .map((b) => b.content)
          .where((c) => c.isNotEmpty)
          .toList();

      final result = await _notionApiService.exportProject(
        title: '${page.iconEmoji} ${page.title}',
        tasks: tasks,
        notes: notes,
      );

      _isExporting = false;
      if (result != null) {
        _lastExportStatus = '¡Exportado exitosamente a Notion!';
        notifyListeners();
        return true;
      } else {
        _lastExportStatus = 'No se pudo exportar. Verifica tus credenciales de Notion.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isExporting = false;
      _lastExportStatus = 'Error al exportar: $e';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _pagesSub?.cancel();
    super.dispose();
  }
}
