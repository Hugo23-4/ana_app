import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../../domain/entities/news_item.dart';

class NewsFeed {
  final String category;
  final String source;
  final String url;

  const NewsFeed({required this.category, required this.source, required this.url});
}

/// Briefing diario desde feeds RSS/Atom públicos (§21 del Roadmap).
/// Alterna categorías para dar pocas noticias variadas. Sin conexión devuelve
/// una lista vacía: nunca inventa titulares.
class NewsIntegrationService {
  static const defaultFeeds = [
    NewsFeed(
      category: 'IA & Tecnología',
      source: 'Xataka',
      url: 'https://feeds.weblogssl.com/xataka2',
    ),
    NewsFeed(
      category: 'Mercados',
      source: 'Expansión',
      url: 'https://e00-expansion.uecdn.es/rss/mercados.xml',
    ),
    NewsFeed(
      category: 'Productividad',
      source: 'Genbeta',
      url: 'https://feeds.weblogssl.com/genbeta',
    ),
    NewsFeed(
      category: 'España & Europa',
      source: 'EL PAÍS',
      url: 'https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/section/espana/portada',
    ),
  ];

  static const _maxSummaryLength = 220;

  final http.Client _client;
  final List<NewsFeed> feeds;

  NewsIntegrationService({http.Client? client, this.feeds = defaultFeeds})
      : _client = client ?? http.Client();

  Future<List<NewsItem>> fetchCuratedBriefing({int limit = 4, String? category}) async {
    final selected = category == null || category.isEmpty || category == 'Todas'
        ? feeds
        : feeds
            .where((f) => f.category.toLowerCase().contains(category.toLowerCase()))
            .toList();
    final perFeed = await Future.wait(selected.map(_fetch));

    final result = <NewsItem>[];
    for (var i = 0; result.length < limit && perFeed.any((l) => i < l.length); i++) {
      for (final list in perFeed) {
        if (i < list.length && result.length < limit) result.add(list[i]);
      }
    }
    return result;
  }

  Future<List<NewsItem>> _fetch(NewsFeed feed) async {
    try {
      final response = await _client
          .get(Uri.parse(feed.url))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return const [];
      return parseFeed(utf8.decode(response.bodyBytes, allowMalformed: true), feed);
    } catch (e) {
      debugPrint('NewsIntegrationService: ${feed.source}: $e');
      return const [];
    }
  }

  @visibleForTesting
  static List<NewsItem> parseFeed(String body, NewsFeed feed) {
    final document = XmlDocument.parse(body);
    final nodes = [
      ...document.findAllElements('item'),
      ...document.findAllElements('entry'),
    ];

    final items = <NewsItem>[];
    for (final node in nodes) {
      String text(String name) => node.getElement(name)?.innerText.trim() ?? '';

      final title = _plain(text('title'));
      if (title.isEmpty) continue;

      var link = text('link');
      if (link.isEmpty) link = node.getElement('link')?.getAttribute('href') ?? '';

      var summary = _plain(text('description').isNotEmpty ? text('description') : text('summary'));
      if (summary.length > _maxSummaryLength) {
        summary = '${summary.substring(0, _maxSummaryLength).trimRight()}…';
      }

      final date = [text('pubDate'), text('published'), text('updated')]
          .map(parseDate)
          .whereType<DateTime>()
          .firstOrNull;

      items.add(NewsItem(
        id: link.isNotEmpty ? link : '${feed.source}:$title',
        title: title,
        summary: summary,
        category: feed.category,
        source: feed.source,
        // Undated items sort last.
        publishedAt: date ?? DateTime.fromMillisecondsSinceEpoch(0),
        url: link.startsWith('http') ? link : null,
      ));
    }
    // Some feeds are not ordered by date.
    items.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return items;
  }

  /// Admite ISO 8601 (Atom) y RFC 822 (RSS).
  @visibleForTesting
  static DateTime? parseDate(String value) {
    if (value.isEmpty) return null;
    final iso = DateTime.tryParse(value);
    if (iso != null) return iso.toLocal();

    const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
    final match = RegExp(
      r'(\d{1,2}) (\w{3}) (\d{4}) (\d{2}):(\d{2})(?::(\d{2}))?(?: ([+-])(\d{2})(\d{2}))?',
    ).firstMatch(value);
    if (match == null) return null;
    final month = months.indexOf(match[2]!.toLowerCase()) + 1;
    if (month == 0) return null;

    var date = DateTime.utc(
      int.parse(match[3]!),
      month,
      int.parse(match[1]!),
      int.parse(match[4]!),
      int.parse(match[5]!),
      int.parse(match[6] ?? '0'),
    );
    if (match[7] != null) {
      final offset = Duration(hours: int.parse(match[8]!), minutes: int.parse(match[9]!));
      date = match[7] == '+' ? date.subtract(offset) : date.add(offset);
    }
    return date.toLocal();
  }

  static String _plain(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
