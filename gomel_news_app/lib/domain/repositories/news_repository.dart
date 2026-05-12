import '../entities/article.dart';

/// Repository interface defining contract for news data operations
abstract class NewsRepository {
  /// Get news feed (from remote or cache)
  Future<List<Article>> getNewsFeed();

  /// Get article by ID
  Future<Article?> getArticleById(String id);

  /// Search articles
  Future<List<Article>> searchArticles(String query);

  /// Filter articles by category
  Future<List<Article>> filterByCategory(String? category);

  /// Filter articles by date range
  Future<List<Article>> filterByDateRange({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Toggle favorite status
  Future<void> toggleFavorite(String articleId);

  /// Get favorite articles
  Future<List<Article>> getFavoriteArticles();

  /// Mark article as read
  Future<void> markAsRead(String articleId);

  /// Refresh news from remote source
  Future<List<Article>> refreshNews();

  /// Check if offline mode
  bool isOfflineMode();
}
