import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/notion_page.dart';
import 'notion_block_model.dart';

class NotionPageModel extends NotionPage {
  const NotionPageModel({
    required super.id,
    required super.userId,
    required super.title,
    super.iconEmoji,
    super.coverColorHex,
    super.parentPageId,
    super.blocks,
    super.tags,
    required super.createdAt,
    required super.updatedAt,
    super.isFavorite,
  });

  factory NotionPageModel.fromEntity(NotionPage entity) {
    return NotionPageModel(
      id: entity.id,
      userId: entity.userId,
      title: entity.title,
      iconEmoji: entity.iconEmoji,
      coverColorHex: entity.coverColorHex,
      parentPageId: entity.parentPageId,
      blocks: entity.blocks,
      tags: entity.tags,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isFavorite: entity.isFavorite,
    );
  }

  factory NotionPageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawBlocks = data['blocks'] as List<dynamic>? ?? [];

    return NotionPageModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? 'Página sin título',
      iconEmoji: data['iconEmoji'] as String? ?? '📄',
      coverColorHex: data['coverColorHex'] as String?,
      parentPageId: data['parentPageId'] as String?,
      blocks: rawBlocks
          .map((b) => NotionBlockModel.fromMap(b as Map<String, dynamic>))
          .toList(),
      tags: (data['tags'] as List<dynamic>?)?.map((t) => t.toString()).toList() ?? const [],
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  factory NotionPageModel.fromMap(Map<String, dynamic> data, String id) {
    final rawBlocks = data['blocks'] as List<dynamic>? ?? [];

    return NotionPageModel(
      id: id,
      userId: data['userId'] as String? ?? '',
      title: data['title'] as String? ?? 'Página sin título',
      iconEmoji: data['iconEmoji'] as String? ?? '📄',
      coverColorHex: data['coverColorHex'] as String?,
      parentPageId: data['parentPageId'] as String?,
      blocks: rawBlocks
          .map((b) => NotionBlockModel.fromMap(b as Map<String, dynamic>))
          .toList(),
      tags: (data['tags'] as List<dynamic>?)?.map((t) => t.toString()).toList() ?? const [],
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
      isFavorite: data['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'iconEmoji': iconEmoji,
      if (coverColorHex != null) 'coverColorHex': coverColorHex,
      if (parentPageId != null) 'parentPageId': parentPageId,
      'blocks': blocks
          .map((b) => NotionBlockModel.fromEntity(b).toMap())
          .toList(),
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isFavorite': isFavorite,
    };
  }

  static DateTime _parseDate(dynamic val) {
    if (val is Timestamp) return val.toDate();
    if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
    return DateTime.now();
  }
}

