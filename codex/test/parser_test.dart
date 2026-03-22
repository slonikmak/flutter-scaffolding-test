import 'package:codex/src/data/rss_news_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = RssNewsParser();

  test('parses BBC RSS items and extracts image and snippet fields', () {
    const sampleFeed = '''
<rss version="2.0"
  xmlns:media="http://search.yahoo.com/mrss/"
  xmlns:content="http://purl.org/rss/1.0/modules/content/">
  <channel>
    <item>
      <title>Story One</title>
      <link>https://www.bbc.com/news/story-one</link>
      <guid>story-one-guid</guid>
      <description>Short summary.</description>
      <pubDate>Sun, 22 Mar 2026 09:30:00 GMT</pubDate>
      <media:content url="https://cdn.example.com/main.jpg" medium="image">
        <media:thumbnail url="https://cdn.example.com/thumb.jpg" />
      </media:content>
      <content:encoded><![CDATA[<p>Body <strong>snippet</strong>.</p>]]></content:encoded>
    </item>
  </channel>
</rss>
''';

    final articles = parser.parse(sampleFeed);

    expect(articles, hasLength(1));
    expect(articles.first.title, 'Story One');
    expect(articles.first.imageUrl, 'https://cdn.example.com/thumb.jpg');
    expect(articles.first.contentSnippet, 'Body snippet .');
    expect(articles.first.publishedAt?.toUtc().year, 2026);
  });

  test('skips malformed items and tolerates missing optional fields', () {
    const sampleFeed = '''
<rss version="2.0">
  <channel>
    <item>
      <title>Valid Story</title>
      <link>https://www.bbc.com/news/valid</link>
    </item>
    <item>
      <title>Missing link story</title>
    </item>
    <item>
      <link>https://www.bbc.com/news/missing-title</link>
    </item>
  </channel>
</rss>
''';

    final articles = parser.parse(sampleFeed);

    expect(articles, hasLength(1));
    expect(articles.first.description, isEmpty);
    expect(articles.first.imageUrl, isNull);
    expect(articles.first.publishedAt, isNull);
  });
}
