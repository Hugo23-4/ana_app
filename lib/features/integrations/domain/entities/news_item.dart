/// Elemento del briefing informativo sintetizado (§21 del Roadmap).
class NewsItem {
  final String id;
  final String title;
  final String summary;
  final String category; // 'IA & Tecnología', 'Mercados', 'Productividad'
  final String source;
  final DateTime publishedAt;
  final String? url;

  const NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.source,
    required this.publishedAt,
    this.url,
  });
}
