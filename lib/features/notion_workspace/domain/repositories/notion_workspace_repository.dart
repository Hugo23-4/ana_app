import '../entities/notion_page.dart';
import '../entities/notion_block.dart';
import '../entities/notion_import_result.dart';

abstract class NotionWorkspaceRepository {
  /// Obtiene el flujo reactivo de todas las páginas Notion nativas del usuario.
  Stream<List<NotionPage>> getPages();

  /// Guarda o actualiza una página.
  Future<void> savePage(NotionPage page);

  /// Elimina una página por ID.
  Future<void> deletePage(String pageId);

  /// Alterna el estado marcado/desmarcado de un bloque To-Do de forma reactiva e instantánea.
  Future<void> toggleBlockCheck(String pageId, String blockId, bool isChecked);

  /// Añade un nuevo bloque a una página.
  Future<void> addBlock(String pageId, NotionBlock block);

  /// Elimina un bloque de una página.
  Future<void> removeBlock(String pageId, String blockId);

  /// Importa contenido de Notion desde Markdown, CSV o texto plano.
  Future<NotionImportResult> importNotionContent({
    required String rawContent,
    required String fileName,
    String? customTitle,
  });
}

