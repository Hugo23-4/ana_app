import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';
import '../notifiers/notes_notifier.dart';

class DrawNotePage extends StatefulWidget {
  const DrawNotePage({super.key});

  @override
  State<DrawNotePage> createState() => _DrawNotePageState();
}

class _DrawNotePageState extends State<DrawNotePage> {
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );
  bool _isSaving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveDrawing() async {
    if (_controller.isNotEmpty && !_isSaving) {
      setState(() => _isSaving = true);
      try {
        final Uint8List? data = await _controller.toPngBytes();
        if (data != null) {
          if (!mounted) return;
          await context.read<NotesNotifier>().addDrawNote(data);

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dibujo guardado correctamente')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al guardar el dibujo')),
        );
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎨 Dibujar Nota'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            tooltip: 'Limpiar lienzo',
            onPressed: () => _controller.clear(),
          ),
          IconButton(
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            tooltip: 'Guardar dibujo',
            onPressed: _isSaving ? null : _saveDrawing,
          ),
        ],
      ),
      body: Signature(
        controller: _controller,
        backgroundColor: Colors.white,
      ),
    );
  }
}
