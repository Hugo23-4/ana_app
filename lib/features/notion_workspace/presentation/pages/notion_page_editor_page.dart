import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/notion_page.dart';
import '../../domain/entities/notion_block.dart';
import '../notifiers/notion_workspace_notifier.dart';
import '../widgets/notion_block_item_widget.dart';
import '../widgets/block_type_picker_sheet.dart';

class NotionPageEditorPage extends StatefulWidget {
  final NotionPage page;

  const NotionPageEditorPage({super.key, required this.page});

  @override
  State<NotionPageEditorPage> createState() => _NotionPageEditorPageState();
}

class _NotionPageEditorPageState extends State<NotionPageEditorPage> {
  late TextEditingController _titleController;
  late List<NotionBlock> _blocks;
  late String _iconEmoji;
  Timer? _saveDebounceTimer;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.page.title);
    _blocks = List.from(widget.page.blocks);
    _iconEmoji = widget.page.iconEmoji;
  }

  @override
  void dispose() {
    _saveDebounceTimer?.cancel();
    _titleController.dispose();
    super.dispose();
  }

  void _scheduleAutoSave() {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (mounted) _saveChanges();
    });
  }

  void _saveChanges() {
    _saveDebounceTimer?.cancel();
    final updated = widget.page.copyWith(
      title: _titleController.text.trim().isEmpty ? 'Página sin título' : _titleController.text.trim(),
      iconEmoji: _iconEmoji,
      blocks: _blocks,
    );
    context.read<NotionWorkspaceNotifier>().updatePage(updated);
  }

  void _moveBlockUp(int index) {
    if (index <= 0) return;
    setState(() {
      final block = _blocks.removeAt(index);
      _blocks.insert(index - 1, block);
    });
    _saveChanges();
  }

  void _moveBlockDown(int index) {
    if (index >= _blocks.length - 1) return;
    setState(() {
      final block = _blocks.removeAt(index);
      _blocks.insert(index + 1, block);
    });
    _saveChanges();
  }

  void _duplicateBlock(int index) {
    final original = _blocks[index];
    final copy = original.copyWith(
      id: 'blk_${DateTime.now().millisecondsSinceEpoch}',
    );
    setState(() {
      _blocks.insert(index + 1, copy);
    });
    _saveChanges();
  }

  void _exportAsMarkdown() {
    _saveChanges();
    final buffer = StringBuffer();
    final title = _titleController.text.trim().isEmpty ? 'Página sin título' : _titleController.text.trim();
    buffer.writeln('# $_iconEmoji $title\n');

    for (int i = 0; i < _blocks.length; i++) {
      final b = _blocks[i];
      switch (b.type) {
        case NotionBlockType.heading1:
          buffer.writeln('# ${b.content}');
          break;
        case NotionBlockType.heading2:
          buffer.writeln('## ${b.content}');
          break;
        case NotionBlockType.heading3:
          buffer.writeln('### ${b.content}');
          break;
        case NotionBlockType.todo:
          buffer.writeln('- [${b.isChecked ? 'x' : ' '}] ${b.content}');
          break;
        case NotionBlockType.bullet:
          buffer.writeln('- ${b.content}');
          break;
        case NotionBlockType.numbered:
          buffer.writeln('${i + 1}. ${b.content}');
          break;
        case NotionBlockType.callout:
          buffer.writeln('> ${b.calloutEmoji ?? '💡'} ${b.content}');
          break;
        case NotionBlockType.quote:
          buffer.writeln('> ${b.content}');
          break;
        case NotionBlockType.divider:
          buffer.writeln('---');
          break;
        case NotionBlockType.paragraph:
          buffer.writeln(b.content);
          break;
      }
      buffer.writeln();
    }

    Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Página copiada como Markdown en el portapapeles! 📋'),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  void _addBlock(NotionBlockType type) {
    setState(() {
      _blocks.add(NotionBlock(
        id: 'blk_${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        content: '',
      ));
    });
    _saveChanges();
  }

  void _changeEmoji() {
    const commonEmojis = ['📄', '📓', '💡', '🚀', '✅', '🎯', '📚', '🧠', '💼', '🏡', '🎨', '🔥', '⭐', '🌱'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elige un icono', style: TextStyle(fontSize: 16)),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: commonEmojis.map((e) {
            return InkWell(
              onTap: () {
                setState(() => _iconEmoji = e);
                _saveChanges();
                Navigator.pop(ctx);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _iconEmoji == e ? Colors.grey.shade200 : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(e, style: const TextStyle(fontSize: 26)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<NotionWorkspaceNotifier>();

    return PopScope(
      onPopInvokedWithResult: (_, __) => _saveChanges(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _titleController.text.isEmpty ? 'Página' : _titleController.text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.copy_all_outlined),
              tooltip: 'Copiar como Markdown',
              onPressed: _exportAsMarkdown,
            ),
            IconButton(
              icon: const Icon(Icons.cloud_upload_outlined),
              tooltip: 'Exportar a Notion Oficial',
              onPressed: () async {
                _saveChanges();
                final current = widget.page.copyWith(
                  title: _titleController.text,
                  iconEmoji: _iconEmoji,
                  blocks: _blocks,
                );
                final success = await notifier.exportPageToRemoteNotion(current);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(notifier.lastExportStatus ?? (success ? 'Exportado' : 'Fallo')),
                      backgroundColor: success ? Colors.teal : Colors.red,
                    ),
                  );
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar página',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('¿Eliminar página?'),
                    content: const Text('Esta acción eliminará la página y todos sus bloques de forma permanente.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        onPressed: () {
                          Navigator.pop(ctx);
                          notifier.deletePage(widget.page.id);
                          Navigator.pop(context);
                        },
                        child: const Text('Eliminar'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                children: [
                  // Icono de página y botón para cambiarlo
                  Row(
                    children: [
                      InkWell(
                        onTap: _changeEmoji,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(_iconEmoji, style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        icon: const Icon(Icons.sentiment_satisfied_alt, size: 16),
                        label: const Text('Cambiar icono', style: TextStyle(fontSize: 12)),
                        onPressed: _changeEmoji,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Título principal editable de la página
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2),
                    decoration: InputDecoration(
                      hintText: 'Página sin título',
                      hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 28),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (_) => _scheduleAutoSave(),
                  ),

                  const Divider(height: 24),

                  // Lista de bloques
                  ...List.generate(_blocks.length, (index) {
                    final b = _blocks[index];
                    return NotionBlockItemWidget(
                      key: ValueKey(b.id),
                      block: b,
                      index: index,
                      totalCount: _blocks.length,
                      onContentChanged: (newText) {
                        _blocks[index] = b.copyWith(content: newText);
                        _scheduleAutoSave();
                      },
                      onCheckedChanged: (checked) {
                        setState(() {
                          _blocks[index] = b.copyWith(isChecked: checked);
                        });
                        _saveChanges();
                      },
                      onDelete: () {
                        setState(() {
                          _blocks.removeAt(index);
                        });
                        _saveChanges();
                      },
                      onChangeType: () async {
                        final selected = await BlockTypePickerSheet.show(context);
                        if (selected != null) {
                          setState(() {
                            _blocks[index] = b.copyWith(type: selected);
                          });
                          _saveChanges();
                        }
                      },
                      onMoveUp: () => _moveBlockUp(index),
                      onMoveDown: () => _moveBlockDown(index),
                      onDuplicate: () => _duplicateBlock(index),
                    );
                  }),

                  const SizedBox(height: 12),

                  // Botón inline para añadir bloque
                  InkWell(
                    onTap: () async {
                      final selected = await BlockTypePickerSheet.show(context);
                      if (selected != null) _addBlock(selected);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(Icons.add, size: 18, color: Colors.grey.shade500),
                          const SizedBox(width: 8),
                          Text('Escribe o pulsa para añadir bloque...', style: TextStyle(color: Colors.grey.shade500, fontSize: 13.5)),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),

            // Barra inferior rápida de inserción
            _buildBottomToolbar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomToolbar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 4, offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('Bloque'),
                onPressed: () async {
                  final selected = await BlockTypePickerSheet.show(context);
                  if (selected != null) _addBlock(selected);
                },
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Text('☑️', style: TextStyle(fontSize: 14)),
                label: const Text('To-Do'),
                onPressed: () => _addBlock(NotionBlockType.todo),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Text('•', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                label: const Text('Viñeta'),
                onPressed: () => _addBlock(NotionBlockType.bullet),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Text('H2', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                label: const Text('Título'),
                onPressed: () => _addBlock(NotionBlockType.heading2),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Text('💡', style: TextStyle(fontSize: 14)),
                label: const Text('Destacado'),
                onPressed: () => _addBlock(NotionBlockType.callout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

