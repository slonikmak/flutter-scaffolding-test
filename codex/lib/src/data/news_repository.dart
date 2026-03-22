import '../models/news_article.dart';

abstract class NewsRepository {
  Future<List<NewsArticle>> fetchTopStories({bool forceRefresh = false});
}

class NewsFetchException implements Exception {
  const NewsFetchException(this.message);

  final String message;

  @override
  String toString() => 'NewsFetchException: $message';
}
