import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../notifiers/notes_notifier.dart';
import 'draw_note_page.dart';
import 'package:ana_app/core/widgets/empty_state_view.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addNoteDialog() {
    _controller.clear();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Nueva nota de texto'),
        content: TextField(
          controller: _controller,
          maxLines: 5,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Escribe tu nota...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(dialogCtx),
          ),
          ElevatedButton(
            child: const Text('Guardar'),
            onPressed: () async {
              final text = _controller.text.trim();
              if (text.isEmpty) return;

              await context.read<NotesNotifier>().addTextNote(text);
              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
              }
            },
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String noteId) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('¿Eliminar nota?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.pop(dialogCtx),
          ),
          ElevatedButton(
            child: const Text('Eliminar'),
            onPressed: () async {
              await context.read<NotesNotifier>().deleteNote(noteId);
              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNoteImage(String url) {
    if (url.startsWith('data:image')) {
      final commaIndex = url.indexOf(',');
      final base64Str = commaIndex != -1 ? url.substring(commaIndex + 1) : url;
      final bytes = base64Decode(base64Str);
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          bytes,
          height: 180,
          fit: BoxFit.contain,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        height: 180,
        fit: BoxFit.contain,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<NotesNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('📝 Mis Notas'),
        centerTitle: true,
      ),
      body: notifier.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifier.notes.isEmpty
              ? EmptyStateView(
                  icon: Icons.note_alt_outlined,
                  title: 'Tu bloc de notas está vacío',
                  description: 'Guarda ideas rápidas, textos importantes o crea notas dibujadas a mano alzada.',
                  actionLabel: 'Escribir nota',
                  actionIcon: Icons.edit_note_rounded,
                  accentColor: Colors.amber.shade800,
                  onActionPressed: () => _addNoteDialog(),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: notifier.notes.length,
                  itemBuilder: (_, index) {
                    final note = notifier.notes[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        title: note.type == 'draw' && note.imageUrl != null
                            ? _buildNoteImage(note.imageUrl!)
                            : Text(
                                note.content,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 16),
                              ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            note.createdAt.toLocal().toString().substring(0, 16),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _confirmDelete(note.id),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'textNote',
            onPressed: _addNoteDialog,
            tooltip: 'Nota de texto',
            child: const Icon(Icons.note_add),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'drawNote',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const DrawNotePage(),
              ));
            },
            tooltip: 'Dibujar nota',
            child: const Icon(Icons.brush),
          ),
        ],
      ),
    );
  }
}
