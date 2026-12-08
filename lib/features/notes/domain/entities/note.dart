class Note {
  final String id;
  final String content;
  final DateTime createdAt;
  final String? imageUrl;
  final String type; // "text" o "draw"

  const Note({
    required this.id,
    required this.content,
    required this.createdAt,
    this.imageUrl,
    this.type = 'text',
  });
}
