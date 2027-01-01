import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:upsc_quiz_master/data/services/upsc_news_service.dart';

void main() {
  group('UpscNewsService', () {
    test('parses, attributes and classifies The Hindu RSS items', () async {
      final client = MockClient((request) async => http.Response('''
        <?xml version="1.0" encoding="UTF-8"?>
        <rss version="2.0"><channel>
          <item>
            <title>Supreme Court delivers a constitutional judgement</title>
            <link>https://www.thehindu.com/news/national/example/article.xml</link>
            <description><![CDATA[An update on the Constitution and Supreme Court.]]></description>
            <pubDate>Wed, 31 Dec 2026 10:00:00 GMT</pubDate>
          </item>
        </channel></rss>
      ''', 200));
      final service = UpscNewsService(client: client);
      addTearDown(service.dispose);

      final articles = await service.fetchLatest();

      expect(articles, hasLength(1));
      expect(articles.single.source, 'The Hindu');
      expect(articles.single.category, 'Polity & Governance');
      expect(articles.single.relevanceReason,
          'GS II · Constitution, polity and governance');
      expect(articles.single.url,
          'https://www.thehindu.com/news/national/example/article.xml');
      expect(articles.single.publishedAt, isNotNull);
      expect(articles.single.summary, contains('Supreme Court'));
    });

    test('returns an empty list for unavailable feeds', () async {
      final client = MockClient(
          (request) async => http.Response('Service unavailable', 503));
      final service = UpscNewsService(client: client);
      addTearDown(service.dispose);

      expect(await service.fetchLatest(), isEmpty);
    });

    test('deduplicates identical article links from different feeds', () async {
      final client = MockClient((request) async => http.Response('''
        <rss><channel><item>
          <title>RBI announces monetary policy update</title>
          <link>https://www.thehindu.com/business/example.xml</link>
          <description>RBI and monetary policy</description>
          <pubDate>Wed, 31 Dec 2026 10:00:00 GMT</pubDate>
        </item></channel></rss>
      ''', 200));
      final service = UpscNewsService(client: client);
      addTearDown(service.dispose);

      final articles = await service.fetchLatest();

      expect(articles.length, 1);
    });
  });
}
