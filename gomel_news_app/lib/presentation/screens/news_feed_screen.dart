import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/news_feed_bloc.dart';
import '../widgets/news_card.dart';
import 'settings_screen.dart';
import 'article_detail_screen.dart';

// Import for SmartRefresher - using standard RefreshIndicator instead

/// Main news feed screen
class NewsFeedScreen extends StatefulWidget {
  final SharedPreferences prefs;
  
  const NewsFeedScreen({Key? key, required this.prefs}) : super(key: key);

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    context.read<NewsFeedBloc>().add(const LoadNewsFeed());
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    context.read<NewsFeedBloc>().add(const RefreshNewsFeed());
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Сильные Новости'),
        actions: [
          // Theme toggle button
          Builder(
            builder: (context) => IconButton(
              icon: Icon(
                Theme.of(context).brightness == Brightness.dark
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: () => _toggleTheme(context),
            ),
          ),
          // Settings button
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsScreen(prefs: widget.prefs)),
            ),
          ),
        ],
      ),
      body: BlocBuilder<NewsFeedBloc, NewsFeedState>(
        builder: (context, state) {
          if (state is NewsFeedInitial || state is NewsFeedLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is NewsFeedError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Ошибка загрузки новостей',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<NewsFeedBloc>().add(const LoadNewsFeed());
                    },
                    child: const Text('Попробовать снова'),
                  ),
                ],
              ),
            );
          }

          if (state is NewsFeedLoaded) {
            final articles = state.articles;

            if (articles.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.newspaper, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      'Нет новостей',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.isOfflineMode ? 'Работа в оффлайн-режиме' : 'Новости загружаются',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView.builder(
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article = articles[index];
                  return NewsCard(
                    article: article,
                    onTap: () {
                      context.read<NewsFeedBloc>().add(
                        MarkAsRead(articleId: article.id),
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ArticleDetailScreen(
                            article: article,
                            prefs: widget.prefs,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }

          return const Center(child: Text('Неизвестное состояние'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onRefresh,
        child: _isRefreshing 
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.refresh),
      ),
    );
  }

  void _toggleTheme(BuildContext context) {
    // This will be handled by the theme provider in the full implementation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Переключение темы доступно в настройках')),
    );
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }
}
