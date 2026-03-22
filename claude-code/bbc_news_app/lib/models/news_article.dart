class NewsArticle {
  final String title;
  final String description;
  final String link;
  final String pubDate;
  final String? imageUrl;

  NewsArticle({
    required this.title,
    required this.description,
    required this.link,
    required this.pubDate,
    this.imageUrl,
  });

  factory NewsArticle.fromXml(Map<String, String> data) {
    return NewsArticle(
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      link: data['link'] ?? '',
      pubDate: data['pubDate'] ?? '',
      imageUrl: data['imageUrl'],
    );
  }
}
