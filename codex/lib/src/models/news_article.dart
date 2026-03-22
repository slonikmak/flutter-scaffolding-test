class NewsArticle {
  const NewsArticle({
    required this.title,
    required this.link,
    required this.guid,
    required this.description,
    required this.publishedAt,
    required this.imageUrl,
    required this.contentSnippet,
  });

  final String title;
  final String link;
  final String guid;
  final String description;
  final DateTime? publishedAt;
  final String? imageUrl;
  final String? contentSnippet;
}
