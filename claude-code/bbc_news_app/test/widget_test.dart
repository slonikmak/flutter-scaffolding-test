import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bbc_news_app/models/news_article.dart';
import 'package:bbc_news_app/providers/news_provider.dart';
import 'package:bbc_news_app/screens/news_list_screen.dart';
import 'package:bbc_news_app/screens/news_detail_screen.dart';

// --- NewsArticle model tests ---

void main() {
  group('NewsArticle', () {
    test('fromXml creates article with all fields', () {
      final article = NewsArticle.fromXml({
        'title': 'Test Title',
        'description': 'Test description',
        'link': 'https://example.com',
        'pubDate': 'Mon, 01 Jan 2024 12:00:00 GMT',
        'imageUrl': 'https://example.com/image.jpg',
      });

      expect(article.title, 'Test Title');
      expect(article.description, 'Test description');
      expect(article.link, 'https://example.com');
      expect(article.pubDate, 'Mon, 01 Jan 2024 12:00:00 GMT');
      expect(article.imageUrl, 'https://example.com/image.jpg');
    });

    test('fromXml handles missing fields with empty strings', () {
      final article = NewsArticle.fromXml({});

      expect(article.title, '');
      expect(article.description, '');
      expect(article.link, '');
      expect(article.pubDate, '');
      expect(article.imageUrl, isNull);
    });
  });

  // --- NewsProvider initial state tests ---

  group('NewsProvider', () {
    test('starts with empty articles and no error', () {
      final provider = NewsProvider();

      expect(provider.articles, isEmpty);
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
    });
  });

  // --- UI tests with mock data ---

  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: ChangeNotifierProvider(
        create: (_) => NewsProvider(),
        child: child,
      ),
    );
  }

  group('NewsDetailScreen', () {
    final testArticle = NewsArticle(
      title: 'Breaking News',
      description: 'Something important happened today.',
      link: 'https://bbc.com/news/article',
      pubDate: 'Mon, 01 Jan 2024 12:00:00 GMT',
    );

    testWidgets('displays article title and description', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: NewsDetailScreen(article: testArticle)),
      );

      expect(find.text('Breaking News'), findsOneWidget);
      expect(find.text('Something important happened today.'), findsOneWidget);
    });

    testWidgets('displays pubDate', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: NewsDetailScreen(article: testArticle)),
      );

      expect(find.text('Mon, 01 Jan 2024 12:00:00 GMT'), findsOneWidget);
    });

    testWidgets('shows Read Full Article button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: NewsDetailScreen(article: testArticle)),
      );

      expect(find.text('Read Full Article'), findsOneWidget);
    });
  });

  group('NewsCard', () {
    final testArticle = NewsArticle(
      title: 'Card Title',
      description: 'Card description text.',
      link: 'https://bbc.com/news/1',
      pubDate: 'Tue, 02 Jan 2024 10:00:00 GMT',
    );

    testWidgets('renders title and description', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsCard(article: testArticle)),
        ),
      );

      expect(find.text('Card Title'), findsOneWidget);
      expect(find.text('Card description text.'), findsOneWidget);
    });

    testWidgets('tapping card navigates to detail screen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsCard(article: testArticle)),
        ),
      );

      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      expect(find.byType(NewsDetailScreen), findsOneWidget);
    });
  });

  group('NewsListScreen', () {
    testWidgets('shows BBC News title in AppBar', (tester) async {
      await tester.pumpWidget(buildTestApp(const NewsListScreen()));

      expect(find.text('BBC News'), findsOneWidget);
    });
  });
}
