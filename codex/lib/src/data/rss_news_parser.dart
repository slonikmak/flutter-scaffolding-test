import 'dart:io';

import 'package:xml/xml.dart';

import '../models/news_article.dart';

class RssNewsParser {
  const RssNewsParser();

  List<NewsArticle> parse(String rawXml) {
    try {
      final document = XmlDocument.parse(rawXml);
      final items = document
          .descendants
          .whereType<XmlElement>()
          .where((element) => element.name.local == 'item');

      return items.map(_parseItem).whereType<NewsArticle>().toList();
    } on XmlParserException catch (error) {
      throw FormatException('Invalid RSS XML.', error);
    }
  }

  NewsArticle? _parseItem(XmlElement item) {
    final title = _childText(item, 'title');
    final link = _childText(item, 'link');

    if (title.isEmpty || link.isEmpty) {
      return null;
    }

    final guidText = _childText(item, 'guid');
    final description = _normalizeText(_childText(item, 'description'));
    final contentSnippet = _extractContentSnippet(item);

    return NewsArticle(
      title: title,
      link: link,
      guid: guidText.isEmpty ? link : guidText,
      description: description,
      publishedAt: _parsePublishedAt(_childText(item, 'pubDate')),
      imageUrl: _extractImageUrl(item),
      contentSnippet:
          contentSnippet == null || contentSnippet.isEmpty
              ? null
              : contentSnippet,
    );
  }

  String _childText(XmlElement parent, String localName) {
    for (final child in parent.childElements) {
      if (child.name.local == localName) {
        return child.innerText.trim();
      }
    }
    return '';
  }

  DateTime? _parsePublishedAt(String value) {
    if (value.isEmpty) {
      return null;
    }

    try {
      return HttpDate.parse(value);
    } on FormatException {
      return DateTime.tryParse(value);
    }
  }

  String? _extractImageUrl(XmlElement item) {
    for (final element in item.descendants.whereType<XmlElement>()) {
      if (element.name.local == 'thumbnail') {
        final thumbnailUrl = element.getAttribute('url')?.trim();
        if (thumbnailUrl != null && thumbnailUrl.isNotEmpty) {
          return thumbnailUrl;
        }
      }
    }

    for (final element in item.descendants.whereType<XmlElement>()) {
      if (element.name.local == 'content') {
        final medium = element.getAttribute('medium');
        final type = element.getAttribute('type');
        final isImage =
            medium == null ||
            medium == 'image' ||
            (type != null && type.startsWith('image/'));
        final contentUrl = element.getAttribute('url')?.trim();
        if (isImage && contentUrl != null && contentUrl.isNotEmpty) {
          return contentUrl;
        }
      }
    }

    return null;
  }

  String? _extractContentSnippet(XmlElement item) {
    for (final child in item.childElements) {
      if (child.name.local == 'encoded') {
        final normalized = _normalizeText(child.innerText);
        if (normalized.isNotEmpty) {
          return normalized;
        }
      }
    }
    return null;
  }

  String _normalizeText(String value) {
    return value
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll(RegExp(r'&nbsp;', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
