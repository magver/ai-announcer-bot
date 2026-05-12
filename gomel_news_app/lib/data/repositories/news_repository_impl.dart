import '../entities/article.dart';
import '../repositories/news_repository.dart';
import '../../data/datasources/news_remote_data_source.dart';
import '../../data/datasources/news_local_data_source.dart';
import '../../data/models/article_dto.dart';

/// Implementation of NewsRepository
class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource _remoteDataSource;
  final NewsLocalDataSource _localDataSource;

  NewsRepositoryImpl({
    required NewsRemoteDataSource remoteDataSource,
    required NewsLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<List<Article>> getNewsFeed() async {
    try {
      // Try to fetch from remote first
      final remoteArticles = await _remoteDataSource.fetchArticles();
      
      // Cache them locally
      await _localDataSource.cacheArticles(remoteArticles);
      
      // Apply favorite and read status from local storage
      return _applyLocalStatus(remoteArticles);
    } catch (e) {
      // Fallback to cached data
      final cachedArticles = await _localDataSource.getCachedArticles();
      return _applyLocalStatus(cachedArticles);
    }
  }

  @override
  Future<List<Article>> refreshNews() async {
    final remoteArticles = await _remoteDataSource.fetchArticles();
    await _localDataSource.cacheArticles(remoteArticles);
    return _applyLocalStatus(remoteArticles);
  }

  @override
  Future<Article?> getArticleById(String id) async {
    final articles = await _localDataSource.getCachedArticles();
    final article = articles.firstWhere((a) => a.id == id, orElse: () => throw Exception('Article not found'));
    
    // Apply local status
    final favoriteIds = _localDataSource.getFavoriteIds();
    final readIds = _localDataSource.getReadIds();
    
    return article.toEntity().copyWith(
      isFavorite: favoriteIds.contains(id),
      isRead: readIds.contains(id),
    );
  }

  @override
  Future<List<Article>> searchArticles(String query) async {
    if (query.isEmpty) {
      return getNewsFeed();
    }
    
    final results = await _localDataSource.searchArticles(query);
    return _applyLocalStatus(results);
  }

  @override
  Future<List<Article>> filterByCategory(String? category) async {
    final results = await _localDataSource.filterByCategory(category);
    return _applyLocalStatus(results);
  }

  @override
  Future<List<Article>> filterByDateRange({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final results = await _localDataSource.filterByDateRange(
      startDate: startDate,
      endDate: endDate,
    );
    return _applyLocalStatus(results);
  }

  @override
  Future<void> toggleFavorite(String articleId) async {
    final currentFavorites = _localDataSource.getFavoriteIds();
    final isFavorite = currentFavorites.contains(articleId);
    await _localDataSource.toggleFavorite(articleId, !isFavorite);
  }

  @override
  Future<List<Article>> getFavoriteArticles() async {
    final results = await _localDataSource.getFavoriteArticles();
    return _applyLocalStatus(results);
  }

  @override
  Future<void> markAsRead(String articleId) async {
    await _localDataSource.markAsRead(articleId);
  }

  @override
  bool isOfflineMode() {
    return _localDataSource.isOfflineMode();
  }

  /// Helper method to apply local status (favorites, read) to articles
  List<Article> _applyLocalStatus(List<ArticleDTO> articles) {
    final favoriteIds = _localDataSource.getFavoriteIds();
    final readIds = _localDataSource.getReadIds();

    return articles.map((dto) {
      return dto.toEntity().copyWith(
        isFavorite: favoriteIds.contains(dto.id),
        isRead: readIds.contains(dto.id),
      );
    }).toList();
  }
}
