import 'dart:async';

import 'package:codex/src/app.dart';
import 'package:codex/src/data/news_repository.dart';
import 'package:codex/src/models/news_article.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows loading state and then renders article list', (
    WidgetTester tester,
  ) async {
    final completer = Completer<List<NewsArticle>>();
    await tester.pumpWidget(
      BbcNewsApp(
        repository: _FakeNewsRepository(
          handler: ({required forceRefresh}) => completer.future,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete([
      _article(title: 'Story One'),
      _article(title: 'Story Two'),
    ]);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('articles-list')), findsOneWidget);
    expect(find.byKey(const ValueKey('article-card-Story One')), findsOneWidget);
    expect(find.byKey(const ValueKey('article-card-Story Two')), findsOneWidget);
  });

  testWidgets('shows empty state when no articles are available', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      BbcNewsApp(
        repository: _FakeNewsRepository(
          handler: ({required forceRefresh}) async => <NewsArticle>[],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No stories available'), findsOneWidget);
    expect(find.text('Refresh'), findsOneWidget);
  });

  testWidgets('shows error state and retries successfully', (
    WidgetTester tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      BbcNewsApp(
        repository: _FakeNewsRepository(
          handler: ({required forceRefresh}) async {
            calls += 1;
            if (calls == 1) {
              throw const NewsFetchException('Unable to load BBC News.');
            }
            return [_article(title: 'Recovered Story')];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load headlines'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('article-card-Recovered Story')),
      findsOneWidget,
    );
  });

  testWidgets('opens detail screen with external link action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      BbcNewsApp(
        repository: _FakeNewsRepository(
          handler:
              ({required forceRefresh}) async => [
                _article(
                  title: 'Open Detail',
                  description: 'Short summary for detail page.',
                ),
              ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('article-card-Open Detail')));
    await tester.pumpAndSettle();

    expect(find.text('Short summary for detail page.'), findsOneWidget);
    expect(find.byKey(const ValueKey('read-on-bbc-button')), findsOneWidget);
  });
}

NewsArticle _article({
  required String title,
  String description = 'Short summary.',
}) {
  return NewsArticle(
    title: title,
    link: 'https://www.bbc.com/news/example',
    guid: title,
    description: description,
    publishedAt: DateTime.utc(2026, 3, 22, 10, 0),
    imageUrl: null,
    contentSnippet: null,
  );
}

class _FakeNewsRepository implements NewsRepository {
  _FakeNewsRepository({required this.handler});

  final Future<List<NewsArticle>> Function({required bool forceRefresh}) handler;

  @override
  Future<List<NewsArticle>> fetchTopStories({bool forceRefresh = false}) {
    return handler(forceRefresh: forceRefresh);
  }
}
