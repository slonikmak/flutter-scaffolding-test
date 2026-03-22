import 'package:http/http.dart' as http;

import '../models/news_article.dart';
import 'news_repository.dart';
import 'rss_news_parser.dart';

class BbcNewsRepository implements NewsRepository {
  BbcNewsRepository({
    required this.client,
    required this.parser,
    this.requestTimeout = const Duration(seconds: 15),
  });

  static final Uri _feedUri = Uri.parse('https://feeds.bbci.co.uk/news/rss.xml');

  final http.Client client;
  final RssNewsParser parser;
  final Duration requestTimeout;

  List<NewsArticle>? _cache;

  @override
  Future<List<NewsArticle>> fetchTopStories({bool forceRefresh = false}) async {
    if (!forceRefresh && _cache != null) {
      return _cache!;
    }

    late final http.Response response;
    try {
      response = await client.get(
        _feedUri,
        headers: const {'Accept': 'application/rss+xml, application/xml'},
      ).timeout(requestTimeout);
    } on Exception {
      throw const NewsFetchException(
        'Unable to load BBC News. Check your connection and try again.',
      );
    }

    if (response.statusCode != 200) {
      throw NewsFetchException(
        'BBC News returned an unexpected response (${response.statusCode}).',
      );
    }

    try {
      final articles = parser.parse(response.body);
      _cache = articles;
      return articles;
    } on FormatException {
      throw const NewsFetchException(
        'Received an unreadable BBC News feed. Please try again.',
      );
    }
  }
}
