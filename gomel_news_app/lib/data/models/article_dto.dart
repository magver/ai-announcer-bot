/// Data Transfer Object for Article
class ArticleDTO {
  final String id;
  final String title;
  final String content;
  final String summary;
  final String? imageUrl;
  final String? category;
  final int pubDateTimestamp;
  final bool isFavorite;
  final bool isRead;
  final String url;

  ArticleDTO({
    required this.id,
    required this.title,
    required this.content,
    required this.summary,
    this.imageUrl,
    this.category,
    required this.pubDateTimestamp,
    this.isFavorite = false,
    this.isRead = false,
    required this.url,
  });

  /// Convert DTO to Domain Entity
  Article toEntity() {
    return Article(
      id: id,
      title: title,
      content: content,
      summary: summary,
      imageUrl: imageUrl,
      category: category,
      pubDate: DateTime.fromMillisecondsSinceEpoch(pubDateTimestamp),
      isFavorite: isFavorite,
      isRead: isRead,
      url: url,
    );
  }

  /// Create DTO from Entity
  factory ArticleDTO.fromEntity(Article article) {
    return ArticleDTO(
      id: article.id,
      title: article.title,
      content: article.content,
      summary: article.summary,
      imageUrl: article.imageUrl,
      category: article.category,
      pubDateTimestamp: article.pubDate.millisecondsSinceEpoch,
      isFavorite: article.isFavorite,
      isRead: article.isRead,
      url: article.url,
    );
  }

  /// Create from JSON (for database)
  factory ArticleDTO.fromJson(Map<String, dynamic> json) {
    return ArticleDTO(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      summary: json['summary'] as String,
      imageUrl: json['image_url'] as String?,
      category: json['category'] as String?,
      pubDateTimestamp: json['pub_date'] as int,
      isFavorite: (json['is_favorite'] as int?) == 1,
      isRead: (json['is_read'] as int?) == 1,
      url: json['url'] as String,
    );
  }

  /// Convert to JSON (for database)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'summary': summary,
      'image_url': imageUrl,
      'category': category,
      'pub_date': pubDateTimestamp,
      'is_favorite': isFavorite ? 1 : 0,
      'is_read': isRead ? 1 : 0,
      'url': url,
    };
  }
}
