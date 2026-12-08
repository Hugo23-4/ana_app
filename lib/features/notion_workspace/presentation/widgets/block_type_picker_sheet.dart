import 'package:flutter/material.dart';
import '../../domain/entities/notion_block.dart';

class BlockTypePickerSheet extends StatelessWidget {
  final ValueChanged<NotionBlockType> onSelected;

  const BlockTypePickerSheet({super.key, required this.onSelected});

  static Future<NotionBlockType?> show(BuildContext context) {
    return showModalBottomSheet<NotionBlockType>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => BlockTypePickerSheet(
        onSelected: (type) => Navigator.pop(ctx, type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final types = NotionBlockType.values;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Añadir bloque',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.45),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: types.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, index) {
                  final t = types[index];
                  return ListTile(
                    dense: true,
                    leading: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(t.iconEmoji, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(t.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text(_getSubtitle(t), style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5)),
                    onTap: () => onSelected(t),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSubtitle(NotionBlockType t) {
    switch (t) {
      case NotionBlockType.paragraph:
        return 'Texto estándar sin formato especial.';
      case NotionBlockType.heading1:
        return 'Título de sección grande.';
      case NotionBlockType.heading2:
        return 'Título de subsección mediano.';
      case NotionBlockType.heading3:
        return 'Encabezado pequeño.';
      case NotionBlockType.todo:
        return 'Casilla de verificación interactiva para tareas.';
      case NotionBlockType.bullet:
        return 'Elemento de lista con viñeta simple.';
      case NotionBlockType.numbered:
        return 'Elemento de lista numerada.';
      case NotionBlockType.callout:
        return 'Cuadro destacado con icono para ideas o avisos.';
      case NotionBlockType.quote:
        return 'Cita o frase destacada con barra lateral.';
      case NotionBlockType.divider:
        return 'Línea sutil para separar secciones.';
    }
  }
}

