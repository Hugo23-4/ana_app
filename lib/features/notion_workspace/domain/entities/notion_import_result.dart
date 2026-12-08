import 'notion_page.dart';

/// Resultado estructurado tras procesar un archivo o texto importado de Notion.
class NotionImportResult {
  final bool isSuccess;
  final String message;
  final List<NotionPage> importedPages;
  final int totalBlocksCreated;
  final String? sourceFormat; // 'markdown', 'csv', 'raw_text'

  const NotionImportResult({
    required this.isSuccess,
    required this.message,
    this.importedPages = const [],
    this.totalBlocksCreated = 0,
    this.sourceFormat,
  });

  factory NotionImportResult.success({
    required String message,
    required List<NotionPage> pages,
    int totalBlocks = 0,
    String? format,
  }) {
    return NotionImportResult(
      isSuccess: true,
      message: message,
      importedPages: pages,
      totalBlocksCreated: totalBlocks,
      sourceFormat: format,
    );
  }

  factory NotionImportResult.failure(String error) {
    return NotionImportResult(
      isSuccess: false,
      message: error,
      importedPages: const [],
      totalBlocksCreated: 0,
    );
  }
}

