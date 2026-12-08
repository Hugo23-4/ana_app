import '../../domain/entities/notion_block.dart';

class NotionBlockModel extends NotionBlock {
  const NotionBlockModel({
    required super.id,
    required super.type,
    super.content,
    super.isChecked,
    super.calloutEmoji,
  });

  factory NotionBlockModel.fromEntity(NotionBlock entity) {
    return NotionBlockModel(
      id: entity.id,
      type: entity.type,
      content: entity.content,
      isChecked: entity.isChecked,
      calloutEmoji: entity.calloutEmoji,
    );
  }

  factory NotionBlockModel.fromMap(Map<String, dynamic> map) {
    return NotionBlockModel(
      id: map['id'] as String? ?? '',
      type: _parseType(map['type'] as String?),
      content: map['content'] as String? ?? '',
      isChecked: map['isChecked'] as bool? ?? false,
      calloutEmoji: map['calloutEmoji'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'content': content,
      'isChecked': isChecked,
      if (calloutEmoji != null) 'calloutEmoji': calloutEmoji,
    };
  }

  static NotionBlockType _parseType(String? str) {
    if (str == null) return NotionBlockType.paragraph;
    return NotionBlockType.values.firstWhere(
      (e) => e.name == str,
      orElse: () => NotionBlockType.paragraph,
    );
  }
}

