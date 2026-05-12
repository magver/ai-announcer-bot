import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/article.dart';
import '../bloc/news_feed_bloc.dart';

/// Widget for displaying a single news card in the feed
class NewsCard extends StatelessWidget {
  final Article article;
  final VoidCallback? onTap;
  final bool showFullContent;

  const NewsCard({
    Key? key,
    required this.article,
    this.onTap,
    this.showFullContent = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 200,
                    color: isDark ? Colors.grey[800] : Colors.grey[300],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 200,
                    color: isDark ? Colors.grey[800] : Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, size: 50),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category and Date
                  Row(
                    children: [
                      if (article.category != null && article.category!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            article.category!,
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        DateFormat('dd.MM.yyyy HH:mm').format(article.pubDate),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Title
                  Text(
                    article.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: showFullContent ? null : 3,
                    overflow: showFullContent ? null : TextOverflow.ellipsis,
                  ),

                  if (!showFullContent) ...[
                    const SizedBox(height: 8),

                    // Summary
                    Text(
                      article.summary,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  if (showFullContent) ...[
                    const SizedBox(height: 16),

                    // Full Content
                    Text(
                      article.content,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Favorite button
                      IconButton(
                        icon: Icon(
                          article.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: article.isFavorite ? Colors.red : null,
                        ),
                        onPressed: () {
                          context.read<NewsFeedBloc>().add(
                            ToggleFavorite(articleId: article.id),
                          );
                        },
                      ),

                      // Share button
                      IconButton(
                        icon: const Icon(Icons.share),
                        onPressed: () => _shareArticle(context),
                      ),

                      // Open in browser
                      IconButton(
                        icon: const Icon(Icons.open_in_browser),
                        onPressed: () => _openInBrowser(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareArticle(BuildContext context) {
    Share.share(
      '${article.title}\n\n${article.url}',
      subject: article.title,
    );
  }

  Future<void> _openInBrowser(BuildContext context) async {
    final uri = Uri.parse(article.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть ссылку')),
      );
    }
  }
}
