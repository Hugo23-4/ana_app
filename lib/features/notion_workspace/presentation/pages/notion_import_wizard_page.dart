import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/notion_import_result.dart';
import '../notifiers/notion_workspace_notifier.dart';
import 'notion_page_editor_page.dart';

class NotionImportWizardPage extends StatefulWidget {
  const NotionImportWizardPage({super.key});

  @override
  State<NotionImportWizardPage> createState() => _NotionImportWizardPageState();
}

class _NotionImportWizardPageState extends State<NotionImportWizardPage> {
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _fileNameController = TextEditingController(text: 'mi_espacio_notion.md');
  NotionImportResult? _previewResult;
  bool _isProcessing = false;

  static const _sampleMarkdown = '''# 🚀 Mi Proyecto Importado de Notion

> 💡 Este es un bloque destacado importado con viñetas y tareas.

## Metas Principales
- [ ] Definir arquitectura del nuevo módulo
- [x] Diseñar experiencia visual de Notion
- [ ] Exportar documentación a Markdown

## Recursos y Notas
- Documentación oficial de la API de Notion
- Guía de estilos de Ana App
- Exportación automática sin pérdida de datos
''';

  static const _sampleCsv = '''Nombre,Estado,Prioridad
Crear base de datos,Completada,Alta
Diseñar pantalla de importación,Pendiente,Alta
Revisar lints con flutter analyze,Pendiente,Media
''';

  @override
  void dispose() {
    _contentController.dispose();
    _fileNameController.dispose();
    super.dispose();
  }

  void _generatePreview() {
    final text = _contentController.text.trim();
    if (text.isEmpty) {
      setState(() => _previewResult = null);
      return;
    }

    final notifier = context.read<NotionWorkspaceNotifier>();
    // Simular parseo previo
    notifier.importContent(
      rawContent: text,
      fileName: _fileNameController.text.trim().isEmpty ? 'documento.md' : _fileNameController.text.trim(),
    ).then((result) {
      setState(() => _previewResult = result);
    });
  }

  Future<void> _executeImport() async {
    final text = _contentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isProcessing = true);
    final notifier = context.read<NotionWorkspaceNotifier>();

    final result = await notifier.importContent(
      rawContent: text,
      fileName: _fileNameController.text.trim().isEmpty ? 'documento.md' : _fileNameController.text.trim(),
    );

    setState(() => _isProcessing = false);

    if (mounted) {
      if (result.isSuccess && result.importedPages.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.teal,
          ),
        );
        // Abrir la primera página importada en el editor
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => NotionPageEditorPage(page: result.importedPages.first),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente de Importación', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // Banner introductorio
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.indigo.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                const Text('📥', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Importar exportaciones de Notion',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Pega el contenido Markdown (.md) o CSV de tus páginas y bases de datos exportadas de Notion.',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Plantillas de prueba rápida
          Row(
            children: [
              const Text('Ejemplos rápidos:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              ActionChip(
                label: const Text('Markdown (.md)'),
                onPressed: () {
                  _fileNameController.text = 'proyecto_notion.md';
                  _contentController.text = _sampleMarkdown;
                  _generatePreview();
                },
              ),
              const SizedBox(width: 6),
              ActionChip(
                label: const Text('CSV (.csv)'),
                onPressed: () {
                  _fileNameController.text = 'tareas_notion.csv';
                  _contentController.text = _sampleCsv;
                  _generatePreview();
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Campo de nombre de archivo
          TextField(
            controller: _fileNameController,
            decoration: InputDecoration(
              labelText: 'Nombre de archivo origen (ej. notas.md o tareas.csv)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              isDense: true,
            ),
            onChanged: (_) => _generatePreview(),
          ),

          const SizedBox(height: 12),

          // Área de pegado de contenido
          TextField(
            controller: _contentController,
            maxLines: 8,
            style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
            decoration: InputDecoration(
              hintText: 'Pega aquí el contenido de tu exportación de Notion...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              alignLabelWithHint: true,
            ),
            onChanged: (_) => _generatePreview(),
          ),

          const SizedBox(height: 16),

          // Previsualización en vivo si se detectan bloques
          if (_previewResult != null && _previewResult!.isSuccess) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.teal, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Previsualización: ${_previewResult!.importedPages.first.iconEmoji} ${_previewResult!.importedPages.first.title}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Se crearán ${_previewResult!.totalBlocksCreated} bloques estructurados automáticamente.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Botón de ejecución
          ElevatedButton.icon(
            icon: _isProcessing
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.download_done),
            label: Text(_isProcessing ? 'Importando...' : 'Confirmar e Importar a Mi Espacio'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isProcessing || _contentController.text.trim().isEmpty
                ? null
                : _executeImport,
          ),
        ],
      ),
    );
  }
}

