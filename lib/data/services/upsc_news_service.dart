import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../models/news_article.dart';

/// Reads publisher-provided The Hindu RSS excerpts. TOI RSS is not aggregated:
/// its published terms currently restrict RSS use to personal use.
class UpscNewsService {
  static const timesOfIndiaRssPage =
      'https://timesofindia.indiatimes.com/rss.cms';
  static const timesOfIndiaIndia = 'https://timesofindia.indiatimes.com/india';
  static const feeds = <({String category, String url})>[
    (
      category: 'National',
      url: 'https://www.thehindu.com/news/national/feeder/default.rss'
    ),
    (
      category: 'International Relations',
      url: 'https://www.thehindu.com/news/international/feeder/default.rss'
    ),
    (
      category: 'Science & Technology',
      url: 'https://www.thehindu.com/sci-tech/feeder/default.rss'
    ),
    (
      category: 'Economy',
      url: 'https://www.thehindu.com/business/feeder/default.rss'
    ),
    (
      category: 'Environment',
      url:
          'https://www.thehindu.com/sci-tech/energy-and-environment/feeder/default.rss'
    ),
  ];
  final http.Client _client;
  UpscNewsService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<NewsArticle>> fetchLatest() async {
    final batches = await Future.wait(feeds.map(_fetch));
    final unique = <String, NewsArticle>{};
    for (final article in batches.expand((batch) => batch)) {
      unique.putIfAbsent(article.url, () => article);
    }
    final articles = unique.values.toList()
      ..sort((a, b) => (b.publishedAt ?? DateTime(1970))
          .compareTo(a.publishedAt ?? DateTime(1970)));
    return articles.take(100).toList();
  }

  Future<List<NewsArticle>> _fetch(({String category, String url}) feed) async {
    try {
      final response = await _client.get(Uri.parse(feed.url), headers: {
        'User-Agent': 'UPSCQuizMaster/2.0',
        'Accept': 'application/rss+xml, application/xml, text/xml',
      }).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return const [];
      final xml = XmlDocument.parse(response.body);
      return xml
          .findAllElements('item')
          .map((item) {
            final title = _value(item, 'title');
            final link = _value(item, 'link');
            final raw = _value(item, 'description');
            final date = _value(item, 'pubDate');
            final classified = _classify('$title $raw', feed.category);
            return NewsArticle(
                title: title,
                summary: _plain(raw),
                url: link,
                source: 'The Hindu',
                category: classified.$1,
                relevanceReason: classified.$2,
                publishedAt: DateTime.tryParse(date) ?? _rssDate(date));
          })
          .where((a) => a.title.isNotEmpty && a.url.startsWith('https://'))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  String _value(XmlElement item, String name) =>
      item.getElement(name)?.innerText.trim() ?? '';

  DateTime? _rssDate(String value) {
    try {
      return HttpDate.parse(value);
    } catch (_) {
      return null;
    }
  }

  String _plain(String value) => value
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  (String, String) _classify(String text, String fallback) {
    final value = text.toLowerCase();
    const rules = <(String, List<String>, String)>[
      (
        'Polity & Governance',
        [
          'supreme court',
          'high court',
          'parliament',
          'bill',
          'constitution',
          'governance'
        ],
        'GS II · Constitution, polity and governance'
      ),
      (
        'Economy',
        [
          'rbi',
          'inflation',
          'gdp',
          'budget',
          'fiscal',
          'monetary',
          'gst',
          'economy',
          'sebi'
        ],
        'GS III · Indian economy'
      ),
      (
        'Environment',
        [
          'climate',
          'biodiversity',
          'wildlife',
          'forest',
          'pollution',
          'wetland',
          'conservation'
        ],
        'GS III · Environment and ecology'
      ),
      (
        'Science & Technology',
        [
          'isro',
          'space',
          'artificial intelligence',
          'quantum',
          'semiconductor',
          'biotechnology',
          'technology'
        ],
        'GS III · Science and technology'
      ),
      (
        'International Relations',
        [
          'united nations',
          'bilateral',
          'summit',
          'treaty',
          'diplomatic',
          'geopolitical',
          'brics',
          'g20'
        ],
        'GS II · International relations'
      ),
      (
        'Social Issues',
        [
          'healthcare',
          'education',
          'women',
          'children',
          'poverty',
          'social justice',
          'nutrition'
        ],
        'GS I / GS II · Society and social justice'
      ),
      (
        'Internal Security',
        [
          'terrorism',
          'border security',
          'insurgency',
          'cyber attack',
          'internal security',
          'defence'
        ],
        'GS III · Internal security'
      ),
      (
        'Agriculture',
        [
          'agriculture',
          'farmer',
          'crop',
          'irrigation',
          'food security',
          'minimum support price'
        ],
        'GS III · Agriculture'
      ),
      (
        'History & Culture',
        ['archaeology', 'heritage', 'monument', 'museum', 'freedom movement'],
        'GS I · History and culture'
      ),
    ];
    for (final rule in rules) {
      if (rule.$2.any(value.contains)) return (rule.$1, rule.$3);
    }
    return (fallback, 'Potential syllabus relevance · verify editorially');
  }

  void dispose() => _client.close();
}
