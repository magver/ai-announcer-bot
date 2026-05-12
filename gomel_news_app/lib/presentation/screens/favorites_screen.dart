import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/news_feed_bloc.dart';
import '../widgets/news_card.dart';

/// Favorites screen showing saved articles
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Избранное'),
      ),
      body: BlocBuilder<NewsFeedBloc, NewsFeedState>(
        builder: (context, state) {
          if (state is! NewsFeedLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final favoriteArticles = state.articles.where((a) => a.isFavorite).toList();

          if (favoriteArticles.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'Нет избранных новостей',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Добавляйте новости в избранное, чтобы быстро находить их здесь',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: favoriteArticles.length,
            itemBuilder: (context, index) {
              final article = favoriteArticles[index];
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
        },
      ),
    );
  }
}
