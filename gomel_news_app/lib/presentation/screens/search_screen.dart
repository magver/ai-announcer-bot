import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/news_feed_bloc.dart';
import '../widgets/news_card.dart';

/// Search screen with real-time search functionality
class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _currentQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Поиск новостей...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey[400]),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (value) {
            setState(() {
              _currentQuery = value;
            });
          },
          autofocus: true,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _currentQuery = '';
                });
              },
            ),
        ],
      ),
      body: BlocBuilder<NewsFeedBloc, NewsFeedState>(
        builder: (context, state) {
          if (state is! NewsFeedLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final allArticles = state.articles;

          if (_currentQuery.isEmpty) {
            // Show all articles when no query
            return _buildArticleList(allArticles);
          }

          // Filter articles based on search query
          final filteredArticles = allArticles.where((article) {
            final queryLower = _currentQuery.toLowerCase();
            return article.title.toLowerCase().contains(queryLower) ||
                article.summary.toLowerCase().contains(queryLower) ||
                article.content.toLowerCase().contains(queryLower);
          }).toList();

          if (filteredArticles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'Ничего не найдено',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'По запросу "${_currentQuery}" ничего не найдено',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return _buildArticleList(filteredArticles);
        },
      ),
    );
  }

  Widget _buildArticleList(List articles) {
    return ListView.builder(
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return NewsCard(
          article: article,
          onTap: () {
            context.read<NewsFeedBloc>().add(
              MarkAsRead(articleId: article.id),
            );
            context.push('/article/${article.id}', extra: article);
          },
        );
      },
    );
  }
}
