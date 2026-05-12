import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_dto.dart';

/// Local data source for caching news articles using SharedPreferences and Hive
class NewsLocalDataSource {
  static const String _articlesKey = 'cached_articles';
  static const String _favoritesKey = 'favorite_article_ids';
  static const String _readKey = 'read_article_ids';
  static const String _lastUpdateKey = 'last_update_timestamp';

  final SharedPreferences _prefs;

  NewsLocalDataSource(this._prefs);

  /// Cache articles locally
  Future<void> cacheArticles(List<ArticleDTO> articles) async {
    final existingArticles = await getCachedArticles();
    final Map<String, ArticleDTO> articleMap = {
      for (var article in existingArticles) article.id: article
    };

    // Merge with new articles, avoiding duplicates
    for (final article in articles) {
      articleMap[article.id] = article;
    }

    // Keep only last 100 articles to save space
    final sortedArticles = articleMap.values.toList()
      ..sort((a, b) => b.pubDateTimestamp.compareTo(a.pubDateTimestamp));
    
    final limitedArticles = sortedArticles.take(100).toList();

    final jsonList = limitedArticles.map((a) => a.toJson()).toList();
    await _prefs.setString(_articlesKey, jsonEncode(jsonList));
    await _prefs.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Get cached articles
  Future<List<ArticleDTO>> getCachedArticles() async {
    final jsonString = _prefs.getString(_articlesKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => ArticleDTO.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String articleId, bool isFavorite) async {
    final favorites = getFavoriteIds();
    if (isFavorite) {
      favorites.add(articleId);
    } else {
      favorites.remove(articleId);
    }
    await _prefs.setStringList(_favoritesKey, favorites.toList());
  }

  /// Get favorite article IDs
  Set<String> getFavoriteIds() {
    final list = _prefs.getStringList(_favoritesKey) ?? [];
    return Set.from(list);
  }

  /// Mark article as read
  Future<void> markAsRead(String articleId) async {
    final readArticles = getReadIds();
    readArticles.add(articleId);
    await _prefs.setStringList(_readKey, readArticles.toList());
  }

  /// Get read article IDs
  Set<String> getReadIds() {
    final list = _prefs.getStringList(_readKey) ?? [];
    return Set.from(list);
  }

  /// Get last update timestamp
  int? getLastUpdateTime() {
    return _prefs.getInt(_lastUpdateKey);
  }

  /// Search articles locally
  Future<List<ArticleDTO>> searchArticles(String query) async {
    final articles = await getCachedArticles();
    final lowerQuery = query.toLowerCase();

    return articles.where((article) {
      return article.title.toLowerCase().contains(lowerQuery) ||
          article.summary.toLowerCase().contains(lowerQuery) ||
          article.content.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Filter articles by category
  Future<List<ArticleDTO>> filterByCategory(String? category) async {
    final articles = await getCachedArticles();
    
    if (category == null || category.isEmpty) {
      return articles;
    }

    return articles.where((article) {
      return article.category?.toLowerCase() == category.toLowerCase();
    }).toList();
  }

  /// Filter articles by date range
  Future<List<ArticleDTO>> filterByDateRange({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final articles = await getCachedArticles();

    return articles.where((article) {
      final pubDate = DateTime.fromMillisecondsSinceEpoch(article.pubDateTimestamp);
      
      if (startDate != null && pubDate.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && pubDate.isAfter(endDate)) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Get favorite articles
  Future<List<ArticleDTO>> getFavoriteArticles() async {
    final articles = await getCachedArticles();
    final favoriteIds = getFavoriteIds();

    return articles.where((article) => favoriteIds.contains(article.id)).toList();
  }

  /// Clear cache
  Future<void> clearCache() async {
    await _prefs.remove(_articlesKey);
  }

  /// Check if app is in offline mode (no recent updates)
  bool isOfflineMode() {
    final lastUpdate = getLastUpdateTime();
    if (lastUpdate == null) return true;

    final hoursSinceUpdate = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(lastUpdate)
    ).inHours;

    return hoursSinceUpdate > 24; // Consider offline if no update in 24 hours
  }
}
