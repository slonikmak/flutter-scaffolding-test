import 'package:flutter/material.dart';

import '../../data/news_repository.dart';
import '../../models/news_article.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';

class NewsHomeScreen extends StatefulWidget {
  const NewsHomeScreen({super.key, required this.repository});

  final NewsRepository repository;

  @override
  State<NewsHomeScreen> createState() => _NewsHomeScreenState();
}

class _NewsHomeScreenState extends State<NewsHomeScreen> {
  late Future<List<NewsArticle>> _articlesFuture;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  void _loadArticles({bool forceRefresh = false}) {
    _articlesFuture = widget.repository.fetchTopStories(
      forceRefresh: forceRefresh,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _loadArticles(forceRefresh: true);
    });

    try {
      await _articlesFuture;
    } catch (_) {
      // The FutureBuilder renders the retryable error state.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BBC News')),
      body: FutureBuilder<List<NewsArticle>>(
        future: _articlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final message = switch (snapshot.error) {
              final NewsFetchException error => error.message,
              _ => 'Something went wrong while loading BBC News.',
            };

            return _MessageState(
              icon: Icons.wifi_tethering_error_rounded,
              title: 'Unable to load headlines',
              message: message,
              actionLabel: 'Retry',
              onAction: _retry,
              onRefresh: _refresh,
            );
          }

          final articles = snapshot.data ?? const <NewsArticle>[];
          if (articles.isEmpty) {
            return _MessageState(
              icon: Icons.newspaper_rounded,
              title: 'No stories available',
              message: 'Pull to refresh or try again in a moment.',
              actionLabel: 'Refresh',
              onAction: _refresh,
              onRefresh: _refresh,
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              key: const ValueKey('articles-list'),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: articles.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final article = articles[index];
                return ArticleCard(
                  article: article,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ArticleDetailScreen(article: article),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _retry() async {
    setState(() {
      _loadArticles(forceRefresh: true);
    });
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.onRefresh,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: onAction,
                      child: Text(actionLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
