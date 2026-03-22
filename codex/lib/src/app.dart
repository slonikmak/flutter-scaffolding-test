import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'data/bbc_news_repository.dart';
import 'data/news_repository.dart';
import 'data/rss_news_parser.dart';
import 'presentation/screens/news_home_screen.dart';

class BbcNewsApp extends StatelessWidget {
  BbcNewsApp({super.key, NewsRepository? repository})
    : repository =
          repository ??
          BbcNewsRepository(client: http.Client(), parser: const RssNewsParser());

  final NewsRepository repository;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFB80000),
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BBC News',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
      ),
      home: NewsHomeScreen(repository: repository),
    );
  }
}
