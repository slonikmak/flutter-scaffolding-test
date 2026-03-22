import 'package:codex/src/data/bbc_news_repository.dart';
import 'package:codex/src/data/news_repository.dart';
import 'package:codex/src/data/rss_news_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('returns parsed articles on a successful response', () async {
    final repository = BbcNewsRepository(
      client: MockClient((request) async {
        expect(request.headers['Accept'], contains('application/rss+xml'));
        return http.Response('''
<rss version="2.0">
  <channel>
    <item>
      <title>Story One</title>
      <link>https://www.bbc.com/news/story-one</link>
    </item>
  </channel>
</rss>
''', 200);
      }),
      parser: const RssNewsParser(),
    );

    final articles = await repository.fetchTopStories();

    expect(articles, hasLength(1));
    expect(articles.first.title, 'Story One');
  });

  test('throws a retryable fetch error when the response status is not 200', () {
    final repository = BbcNewsRepository(
      client: MockClient((request) async => http.Response('Not found', 404)),
      parser: const RssNewsParser(),
    );

    expect(
      repository.fetchTopStories,
      throwsA(
        isA<NewsFetchException>().having(
          (error) => error.message,
          'message',
          contains('unexpected response'),
        ),
      ),
    );
  });

  test('throws a retryable fetch error when XML is malformed', () {
    final repository = BbcNewsRepository(
      client: MockClient((request) async => http.Response('<rss', 200)),
      parser: const RssNewsParser(),
    );

    expect(
      repository.fetchTopStories,
      throwsA(
        isA<NewsFetchException>().having(
          (error) => error.message,
          'message',
          contains('unreadable BBC News feed'),
        ),
      ),
    );
  });

  test('throws a retryable fetch error when RSS request times out', () {
    final repository = BbcNewsRepository(
      client: MockClient(
        (request) => Future<http.Response>.delayed(
          const Duration(milliseconds: 80),
          () => http.Response('<rss version="2.0"></rss>', 200),
        ),
      ),
      parser: const RssNewsParser(),
      requestTimeout: const Duration(milliseconds: 20),
    );

    expect(
      repository.fetchTopStories,
      throwsA(
        isA<NewsFetchException>().having(
          (error) => error.message,
          'message',
          contains('Unable to load BBC News'),
        ),
      ),
    );
  });
}
