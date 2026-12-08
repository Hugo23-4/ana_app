import 'package:flutter/material.dart';
import '../../domain/entities/notion_block.dart';

class NotionBlockItemWidget extends StatefulWidget {
  final NotionBlock block;
  final int index;
  final int totalCount;
  final ValueChanged<String> onContentChanged;
  final ValueChanged<bool>? onCheckedChanged;
  final VoidCallback onDelete;
  final VoidCallback onChangeType;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback? onDuplicate;

  const NotionBlockItemWidget({
    super.key,
    required this.block,
    required this.index,
    this.totalCount = 1,
    required this.onContentChanged,
    this.onCheckedChanged,
    required this.onDelete,
    required this.onChangeType,
    this.onMoveUp,
    this.onMoveDown,
    this.onDuplicate,
  });

  @override
  State<NotionBlockItemWidget> createState() => _NotionBlockItemWidgetState();
}

class _NotionBlockItemWidgetState extends State<NotionBlockItemWidget> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.block.content);
  }

  @override
  void didUpdateWidget(covariant NotionBlockItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.block.content != widget.block.content &&
        _controller.text != widget.block.content) {
      _controller.text = widget.block.content;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final block = widget.block;

    if (block.type == NotionBlockType.divider) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1.5)),
            IconButton(
              icon: const Icon(Icons.close, size: 16, color: Colors.grey),
              onPressed: widget.onDelete,
              tooltip: 'Eliminar divisor',
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Prefijo visual según el tipo de bloque
          _buildPrefix(block),

          // Campo de texto editable
          Expanded(child: _buildTextField(block)),

          // Botón de opciones rápidas del bloque
          PopupMenuButton<String>(
            icon: Icon(Icons.more_horiz, size: 18, color: Colors.grey.shade400),
            padding: EdgeInsets.zero,
            onSelected: (val) {
              if (val == 'change_type') {
                widget.onChangeType();
              } else if (val == 'move_up') {
                widget.onMoveUp?.call();
              } else if (val == 'move_down') {
                widget.onMoveDown?.call();
              } else if (val == 'duplicate') {
                widget.onDuplicate?.call();
              } else if (val == 'delete') {
                widget.onDelete();
              }
            },
            itemBuilder: (_) => [
              if (widget.index > 0 && widget.onMoveUp != null)
                const PopupMenuItem(
                  value: 'move_up',
                  child: Row(
                    children: [
                      Icon(Icons.arrow_upward, size: 16),
                      SizedBox(width: 8),
                      Text('Mover arriba', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              if (widget.index < widget.totalCount - 1 && widget.onMoveDown != null)
                const PopupMenuItem(
                  value: 'move_down',
                  child: Row(
                    children: [
                      Icon(Icons.arrow_downward, size: 16),
                      SizedBox(width: 8),
                      Text('Mover abajo', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              if (widget.onDuplicate != null)
                const PopupMenuItem(
                  value: 'duplicate',
                  child: Row(
                    children: [
                      Icon(Icons.copy, size: 16),
                      SizedBox(width: 8),
                      Text('Duplicar bloque', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'change_type',
                child: Row(
                  children: [
                    Icon(Icons.transform, size: 16),
                    SizedBox(width: 8),
                    Text('Cambiar tipo', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 16, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Eliminar bloque', style: TextStyle(fontSize: 13, color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrefix(NotionBlock block) {
    switch (block.type) {
      case NotionBlockType.todo:
        return SizedBox(
          width: 32,
          height: 32,
          child: Checkbox(
            value: block.isChecked,
            activeColor: Colors.teal,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            onChanged: (val) {
              widget.onCheckedChanged?.call(val ?? false);
            },
          ),
        );
      case NotionBlockType.bullet:
        return Container(
          width: 24,
          height: 28,
          alignment: Alignment.center,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey.shade800,
              shape: BoxShape.circle,
            ),
          ),
        );
      case NotionBlockType.numbered:
        return Container(
          width: 28,
          height: 28,
          alignment: Alignment.centerLeft,
          child: Text(
            '${widget.index + 1}.',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        );
      case NotionBlockType.callout:
        return Padding(
          padding: const EdgeInsets.only(top: 4, right: 8),
          child: Text(
            block.calloutEmoji ?? '💡',
            style: const TextStyle(fontSize: 20),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTextField(NotionBlock block) {
    TextStyle style;
    switch (block.type) {
      case NotionBlockType.heading1:
        style = const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.3);
        break;
      case NotionBlockType.heading2:
        style = const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.3);
        break;
      case NotionBlockType.heading3:
        style = const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3);
        break;
      case NotionBlockType.todo:
        style = TextStyle(
          fontSize: 14.5,
          decoration: block.isChecked ? TextDecoration.lineThrough : null,
          color: block.isChecked ? Colors.grey : Colors.black87,
        );
        break;
      case NotionBlockType.quote:
        style = TextStyle(
          fontSize: 14.5,
          fontStyle: FontStyle.italic,
          color: Colors.grey.shade800,
        );
        break;
      default:
        style = const TextStyle(fontSize: 14.5, height: 1.4);
    }

    Widget field = TextField(
      controller: _controller,
      maxLines: null,
      style: style,
      decoration: InputDecoration(
        hintText: block.type == NotionBlockType.paragraph
            ? 'Escribe algo o usa el menú...'
            : block.type.label,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: style.fontSize),
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      ),
      onChanged: widget.onContentChanged,
    );

    if (block.type == NotionBlockType.quote) {
      return Container(
        padding: const EdgeInsets.only(left: 12),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Colors.black87, width: 3)),
        ),
        child: field,
      );
    }

    if (block.type == NotionBlockType.callout) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: field,
      );
    }

    return field;
  }
}

