import '../../domain/entities/notion_block.dart';
import '../../domain/entities/notion_page.dart';
import '../../domain/entities/notion_import_result.dart';

/// Servicio especializado en parsear e ingerir archivos y texto exportados de Notion (§24)
class NotionImporterService {
  /// Parsea un contenido crudo y genera una o más páginas Notion nativas para Ana.
  NotionImportResult parseContent({
    required String rawContent,
    required String fileName,
    required String userId,
    String? customTitle,
  }) {
    final clean = rawContent.trim();
    if (clean.isEmpty) {
      return NotionImportResult.failure('El archivo o texto proporcionado está vacío.');
    }

    final lowerName = fileName.toLowerCase();

    if (lowerName.endsWith('.csv')) {
      return _parseCsv(clean, fileName, userId, customTitle);
    } else {
      // Por defecto procesar como Markdown o texto estructurado de Notion
      return _parseMarkdown(clean, fileName, userId, customTitle);
    }
  }

  NotionImportResult _parseMarkdown(
    String markdown,
    String fileName,
    String userId,
    String? customTitle,
  ) {
    final lines = markdown.split('\n');
    String pageTitle = customTitle ?? '';
    String pageEmoji = '📄';
    final blocks = <NotionBlock>[];

    int blockCounter = 0;
    String nextId() => 'blk_${DateTime.now().millisecondsSinceEpoch}_${blockCounter++}';

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trimRight();
      final trimmed = line.trim();

      if (trimmed.isEmpty) continue;

      // 1. Título principal si no se ha fijado (# Título)
      if (trimmed.startsWith('# ') && pageTitle.isEmpty) {
        pageTitle = trimmed.substring(2).trim();
        // Detectar si el título empieza con un emoji
        final emojiMatch = _extractLeadingEmoji(pageTitle);
        if (emojiMatch != null) {
          pageEmoji = emojiMatch;
          pageTitle = pageTitle.substring(emojiMatch.length).trim();
        }
        continue;
      }

      // 2. Encabezados H1, H2, H3
      if (trimmed.startsWith('### ')) {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.heading3,
          content: trimmed.substring(4).trim(),
        ));
      } else if (trimmed.startsWith('## ')) {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.heading2,
          content: trimmed.substring(3).trim(),
        ));
      } else if (trimmed.startsWith('# ')) {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.heading1,
          content: trimmed.substring(2).trim(),
        ));
      }
      // 3. To-Do checkboxes (- [ ] o - [x])
      else if (trimmed.startsWith('- [ ] ') || trimmed.startsWith('* [ ] ')) {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.todo,
          content: trimmed.substring(6).trim(),
          isChecked: false,
        ));
      } else if (trimmed.startsWith('- [x] ') || trimmed.startsWith('- [X] ') || trimmed.startsWith('* [x] ')) {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.todo,
          content: trimmed.substring(6).trim(),
          isChecked: true,
        ));
      }
      // 4. Viñetas (- o *)
      else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.bullet,
          content: trimmed.substring(2).trim(),
        ));
      }
      // 5. Lista numerada (1. , 2. )
      else if (RegExp(r'^\d+\.\s').hasMatch(trimmed)) {
        final dotIdx = trimmed.indexOf('.');
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.numbered,
          content: trimmed.substring(dotIdx + 1).trim(),
        ));
      }
      // 6. Citas y Callouts (> )
      else if (trimmed.startsWith('> ')) {
        final quoteBody = trimmed.substring(2).trim();
        final emojiMatch = _extractLeadingEmoji(quoteBody);
        if (emojiMatch != null) {
          blocks.add(NotionBlock(
            id: nextId(),
            type: NotionBlockType.callout,
            calloutEmoji: emojiMatch,
            content: quoteBody.substring(emojiMatch.length).trim(),
          ));
        } else {
          blocks.add(NotionBlock(
            id: nextId(),
            type: NotionBlockType.quote,
            content: quoteBody,
          ));
        }
      }
      // 7. Divisor horizontal (--- o ***)
      else if (trimmed == '---' || trimmed == '***' || trimmed == '___') {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.divider,
        ));
      }
      // 8. Párrafo normal
      else {
        blocks.add(NotionBlock(
          id: nextId(),
          type: NotionBlockType.paragraph,
          content: trimmed,
        ));
      }
    }

    // Si no había título `# `, usar el nombre del archivo sin extensión
    if (pageTitle.isEmpty) {
      pageTitle = fileName.replaceAll(RegExp(r'\.[a-zA-Z0-9]+$'), '').replaceAll('_', ' ').replaceAll('-', ' ');
      if (pageTitle.isEmpty) pageTitle = 'Página Importada';
    }

    final page = NotionPage(
      id: 'page_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: pageTitle,
      iconEmoji: pageEmoji,
      blocks: blocks,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return NotionImportResult.success(
      message: 'Página "$pageTitle" importada exitosamente con ${blocks.length} bloques.',
      pages: [page],
      totalBlocks: blocks.length,
      format: 'markdown',
    );
  }

  NotionImportResult _parseCsv(
    String csvText,
    String fileName,
    String userId,
    String? customTitle,
  ) {
    final lines = csvText.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) {
      return NotionImportResult.failure('El archivo CSV no contiene registros.');
    }

    final rawHeaders = lines.first.split(',').map((h) => h.replaceAll('"', '').trim()).toList();
    final blocks = <NotionBlock>[];

    int blockCounter = 0;
    String nextId() => 'blk_csv_${DateTime.now().millisecondsSinceEpoch}_${blockCounter++}';

    // Encabezado descriptivo de base de datos
    blocks.add(NotionBlock(
      id: nextId(),
      type: NotionBlockType.callout,
      calloutEmoji: '📊',
      content: 'Base de datos importada de Notion (${lines.length - 1} filas). Columnas: ${rawHeaders.join(", ")}',
    ));
    blocks.add(NotionBlock(id: nextId(), type: NotionBlockType.divider));

    // Convertir cada fila del CSV en elementos visuales estructurados
    for (int i = 1; i < lines.length; i++) {
      final row = lines[i].split(',').map((c) => c.replaceAll('"', '').trim()).toList();
      if (row.isEmpty || row.every((c) => c.isEmpty)) continue;

      final itemName = row.isNotEmpty ? row.first : 'Elemento $i';
      final details = <String>[];
      for (int c = 1; c < row.length && c < rawHeaders.length; c++) {
        if (row[c].isNotEmpty) {
          details.add('${rawHeaders[c]}: ${row[c]}');
        }
      }

      final content = details.isNotEmpty ? '$itemName (${details.join(" • ")})' : itemName;

      // Si tiene columna de estado o checkbox, convertir a To-Do
      final isDone = row.any((c) => c.toLowerCase() == 'done' || c.toLowerCase() == 'completed' || c.toLowerCase() == 'completada' || c == 'true');
      blocks.add(NotionBlock(
        id: nextId(),
        type: NotionBlockType.todo,
        content: content,
        isChecked: isDone,
      ));
    }

    final title = customTitle ?? fileName.replaceAll(RegExp(r'\.[a-zA-Z0-9]+$'), '').replaceAll('_', ' ');

    final page = NotionPage(
      id: 'page_csv_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: title.isNotEmpty ? title : 'Base de datos Notion',
      iconEmoji: '📊',
      blocks: blocks,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return NotionImportResult.success(
      message: 'Base de datos "$title" importada con ${blocks.length} elementos.',
      pages: [page],
      totalBlocks: blocks.length,
      format: 'csv',
    );
  }

  String? _extractLeadingEmoji(String text) {
    if (text.isEmpty) return null;
    final runes = text.runes.toList();
    if (runes.isNotEmpty) {
      // Emojis básicos y suplementarios
      final first = runes.first;
      if ((first >= 0x1F300 && first <= 0x1FAFF) || (first >= 0x2600 && first <= 0x27BF)) {
        return String.fromCharCode(first);
      }
    }
    return null;
  }
}

