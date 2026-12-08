import 'notion_block.dart';

/// Entidad pura que representa una página nativa en el espacio de trabajo tipo Notion.
class NotionPage {
  final String id;
  final String userId;
  final String title;
  final String iconEmoji;
  final String? coverColorHex;
  final String? parentPageId;
  final List<NotionBlock> blocks;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;

  const NotionPage({
    required this.id,
    required this.userId,
    required this.title,
    this.iconEmoji = '📄',
    this.coverColorHex,
    this.parentPageId,
    this.blocks = const [],
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
  });

  NotionPage copyWith({
    String? id,
    String? userId,
    String? title,
    String? iconEmoji,
    String? coverColorHex,
    String? parentPageId,
    List<NotionBlock>? blocks,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
  }) {
    return NotionPage(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      iconEmoji: iconEmoji ?? this.iconEmoji,
      coverColorHex: coverColorHex ?? this.coverColorHex,
      parentPageId: parentPageId ?? this.parentPageId,
      blocks: blocks ?? this.blocks,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

