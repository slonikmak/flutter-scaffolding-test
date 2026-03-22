import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../models/news_article.dart';

class NewsService {
  static const String _bbcRssUrl = 'https://feeds.bbci.co.uk/news/rss.xml';
  static const Duration _timeout = Duration(seconds: 10);

  Future<List<NewsArticle>> fetchNews() async {
    try {
      final response = await http
          .get(Uri.parse(_bbcRssUrl))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return _parseRss(response.body);
      } else {
        throw Exception('Server returned ${response.statusCode}');
      }
    } on TimeoutException {
      throw Exception('Request timed out. Check your connection.');
    } on SocketException {
      throw Exception('No internet connection.');
    }
  }

  List<NewsArticle> _parseRss(String xmlString) {
    final document = XmlDocument.parse(xmlString);
    final items = document.findAllElements('item');

    return items.map((item) {
      String? imageUrl;

      final mediaThumbnail = item.findElements('media:thumbnail').firstOrNull;
      if (mediaThumbnail != null) {
        imageUrl = mediaThumbnail.getAttribute('url');
      }

      return NewsArticle.fromXml({
        'title': _getElementText(item, 'title'),
        'description': _cleanDescription(_getElementText(item, 'description')),
        'link': _getElementText(item, 'link'),
        'pubDate': _getElementText(item, 'pubDate'),
        'imageUrl': imageUrl ?? '',
      });
    }).toList();
  }

  String _getElementText(XmlElement item, String elementName) {
    final element = item.findElements(elementName).firstOrNull;
    return element?.innerText ?? '';
  }

  String _cleanDescription(String description) {
    return description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .trim();
  }
}
