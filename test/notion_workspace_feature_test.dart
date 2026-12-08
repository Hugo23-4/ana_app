import 'package:flutter_test/flutter_test.dart';
import 'package:ana_app/features/notion_workspace/domain/entities/notion_block.dart';
import 'package:ana_app/features/notion_workspace/domain/entities/notion_page.dart';
import 'package:ana_app/features/notion_workspace/data/models/notion_block_model.dart';
import 'package:ana_app/features/notion_workspace/data/models/notion_page_model.dart';
import 'package:ana_app/features/notion_workspace/data/services/notion_importer_service.dart';
import 'package:ana_app/features/notion_workspace/data/repositories/notion_workspace_repository_impl.dart';
import 'package:ana_app/features/notion_workspace/presentation/notifiers/notion_workspace_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Notion Workspace Entities & Models Tests', () {
    test('NotionBlockTypeMeta labels and emojis are complete', () {
      for (final type in NotionBlockType.values) {
        expect(type.label.isNotEmpty, isTrue);
        expect(type.iconEmoji.isNotEmpty, isTrue);
      }
    });

    test('NotionBlock copyWith updates properties accurately', () {
      const block = NotionBlock(
        id: 'b1',
        type: NotionBlockType.paragraph,
        content: 'Hola Mundo',
        isChecked: false,
      );

      final updated = block.copyWith(
        content: 'Nuevo Texto',
        isChecked: true,
        type: NotionBlockType.todo,
      );

      expect(updated.id, equals('b1'));
      expect(updated.content, equals('Nuevo Texto'));
      expect(updated.isChecked, isTrue);
      expect(updated.type, equals(NotionBlockType.todo));
    });

    test('NotionBlockModel serializes to and from Map safely', () {
      const block = NotionBlock(
        id: 'b2',
        type: NotionBlockType.callout,
        content: 'Aviso importante',
        calloutEmoji: '💡',
      );

      final model = NotionBlockModel.fromEntity(block);
      final map = model.toMap();

      expect(map['id'], equals('b2'));
      expect(map['type'], equals('callout'));
      expect(map['content'], equals('Aviso importante'));
      expect(map['calloutEmoji'], equals('💡'));

      final reconstructed = NotionBlockModel.fromMap(map);
      expect(reconstructed.id, equals('b2'));
      expect(reconstructed.type, equals(NotionBlockType.callout));
      expect(reconstructed.calloutEmoji, equals('💡'));
    });

    test('NotionPageModel serializes to and from Map without losing blocks', () {
      final now = DateTime.now();
      final page = NotionPage(
        id: 'p1',
        userId: 'u123',
        title: 'Mi Proyecto',
        iconEmoji: '🚀',
        blocks: const [
          NotionBlock(id: 'blk_1', type: NotionBlockType.heading1, content: 'Inicio'),
          NotionBlock(id: 'blk_2', type: NotionBlockType.todo, content: 'Tarea 1', isChecked: true),
        ],
        createdAt: now,
        updatedAt: now,
      );

      final model = NotionPageModel.fromEntity(page);
      final firestoreMap = model.toFirestore();

      expect(firestoreMap['title'], equals('Mi Proyecto'));
      expect(firestoreMap['iconEmoji'], equals('🚀'));
      final blocksList = firestoreMap['blocks'] as List<dynamic>;
      expect(blocksList.length, equals(2));

      final reconstructed = NotionPageModel.fromMap({
        'userId': 'u123',
        'title': 'Mi Proyecto',
        'iconEmoji': '🚀',
        'blocks': blocksList,
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
        'isFavorite': false,
      }, 'p1');

      expect(reconstructed.id, equals('p1'));
      expect(reconstructed.blocks.length, equals(2));
      expect(reconstructed.blocks[1].isChecked, isTrue);
    });
  });

  group('NotionImporterService Tests (§24)', () {
    late NotionImporterService importer;

    setUp(() {
      importer = NotionImporterService();
    });

    test('Rechaza contenido vacío con mensaje descriptivo', () {
      final result = importer.parseContent(
        rawContent: '   ',
        fileName: 'vacio.md',
        userId: 'u1',
      );
      expect(result.isSuccess, isFalse);
      expect(result.message, contains('vacío'));
    });

    test('Parsea Markdown de Notion reconociendo título, emojis, tareas y bloques', () {
      const markdown = '''# 🎯 Estrategia Q4

> 💡 Enfocarse en la experiencia del usuario.

## Tareas Clave
- [ ] Desarrollar módulo de Notion
- [x] Diseñar arquitectura limpia
- [X] Validar pruebas unitarias

### Notas y Referencias
- Documentación oficial de Flutter
1. Primer paso
2. Segundo paso
---
Texto explicativo al final.
''';

      final result = importer.parseContent(
        rawContent: markdown,
        fileName: 'estrategia.md',
        userId: 'u1',
      );

      expect(result.isSuccess, isTrue);
      expect(result.importedPages.length, equals(1));

      final page = result.importedPages.first;
      expect(page.title, equals('Estrategia Q4'));
      expect(page.iconEmoji, equals('🎯'));

      // Verificar tipos de bloques creados
      final types = page.blocks.map((b) => b.type).toList();
      expect(types, contains(NotionBlockType.callout));
      expect(types, contains(NotionBlockType.heading2));
      expect(types, contains(NotionBlockType.todo));
      expect(types, contains(NotionBlockType.heading3));
      expect(types, contains(NotionBlockType.bullet));
      expect(types, contains(NotionBlockType.numbered));
      expect(types, contains(NotionBlockType.divider));
      expect(types, contains(NotionBlockType.paragraph));

      // Verificar estados de checkbox
      final todos = page.blocks.where((b) => b.type == NotionBlockType.todo).toList();
      expect(todos.length, equals(3));
      expect(todos[0].isChecked, isFalse);
      expect(todos[1].isChecked, isTrue);
      expect(todos[2].isChecked, isTrue);
    });

    test('Parsea archivo CSV de Notion y genera bloques de base de datos', () {
      const csv = '''Nombre,Estado,Responsable
Diseñar pantallas,Done,Hugo
Implementar backend,In Progress,Ana
Escribir tests,Pending,Hugo
''';

      final result = importer.parseContent(
        rawContent: csv,
        fileName: 'sprint_tasks.csv',
        userId: 'u1',
      );

      expect(result.isSuccess, isTrue);
      final page = result.importedPages.first;
      expect(page.title, contains('sprint tasks'));
      expect(page.iconEmoji, equals('📊'));

      // Debe incluir bloque de callout informativo + divisor + tareas
      expect(page.blocks.first.type, equals(NotionBlockType.callout));
      expect(page.blocks[1].type, equals(NotionBlockType.divider));

      final todos = page.blocks.where((b) => b.type == NotionBlockType.todo).toList();
      expect(todos.length, equals(3));
      expect(todos[0].content, contains('Diseñar pantallas'));
      expect(todos[0].isChecked, isTrue); // 'Done' mapeado a true
      expect(todos[1].isChecked, isFalse);
    });
  });

  group('NotionWorkspaceRepository & Notifier Tests', () {
    test('Repository guarda, recupera y elimina páginas reactivamente', () async {
      final repo = NotionWorkspaceRepositoryImpl();
      final pagesStream = repo.getPages();

      final initial = await pagesStream.first;
      expect(initial, isEmpty);

      final page = NotionPage(
        id: 'p_test_1',
        userId: 'guest_user',
        title: 'Documento 1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        blocks: const [
          NotionBlock(id: 'blk_1', type: NotionBlockType.todo, content: 'Comprar café', isChecked: false),
        ],
      );

      await repo.savePage(page);

      // Alternar estado de tarea
      await repo.toggleBlockCheck('p_test_1', 'blk_1', true);

      // Añadir bloque
      await repo.addBlock('p_test_1', const NotionBlock(id: 'blk_2', type: NotionBlockType.paragraph, content: 'Nota'));

      // Eliminar bloque
      await repo.removeBlock('p_test_1', 'blk_2');

      // Eliminar página
      await repo.deletePage('p_test_1');
    });

    test('NotionWorkspaceNotifier gestiona ciclo de vida de páginas', () async {
      final repo = NotionWorkspaceRepositoryImpl();
      final notifier = NotionWorkspaceNotifier(repository: repo);

      expect(notifier.pages, isEmpty);

      final created = await notifier.createPage(
        title: 'Sprint Backlog',
        iconEmoji: '🏃',
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(created.title, equals('Sprint Backlog'));
      expect(notifier.pages.length, equals(1));
      expect(notifier.pages.first.iconEmoji, equals('🏃'));

      await notifier.toggleBlockCheck(created.id, created.blocks.first.id, true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(notifier.pages.first.blocks.first.isChecked, isTrue);

      await notifier.deletePage(created.id);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(notifier.pages, isEmpty);

      notifier.dispose();
    });
  });
}
