/// Domain entity representing a news article
class Article {
  final String id;
  final String title;
  final String content;
  final String summary;
  final String? imageUrl;
  final String? category;
  final DateTime pubDate;
  final bool isFavorite;
  final bool isRead;
  final String url;

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.summary,
    this.imageUrl,
    this.category,
    required this.pubDate,
    this.isFavorite = false,
    this.isRead = false,
    required this.url,
  });

  Article copyWith({
    String? id,
    String? title,
    String? content,
    String? summary,
    String? imageUrl,
    String? category,
    DateTime? pubDate,
    bool? isFavorite,
    bool? isRead,
    String? url,
  }) {
    return Article(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      pubDate: pubDate ?? this.pubDate,
      isFavorite: isFavorite ?? this.isFavorite,
      isRead: isRead ?? this.isRead,
      url: url ?? this.url,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Article && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
