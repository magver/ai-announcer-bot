part of 'news_feed_bloc.dart';

/// Base state for news feed
abstract class NewsFeedState extends Equatable {
  const NewsFeedState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class NewsFeedInitial extends NewsFeedState {
  const NewsFeedInitial();
}

/// Loading state
class NewsFeedLoading extends NewsFeedState {
  const NewsFeedLoading();
}

/// Loaded state with articles
class NewsFeedLoaded extends NewsFeedState {
  final List<Article> articles;
  final bool isOfflineMode;
  final bool isRefreshing;
  final String? errorMessage;

  const NewsFeedLoaded({
    required this.articles,
    this.isOfflineMode = false,
    this.isRefreshing = false,
    this.errorMessage,
  });

  NewsFeedLoaded copyWith({
    List<Article>? articles,
    bool? isOfflineMode,
    bool? isRefreshing,
    String? errorMessage,
  }) {
    return NewsFeedLoaded(
      articles: articles ?? this.articles,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [articles, isOfflineMode, isRefreshing, errorMessage];
}

/// Error state
class NewsFeedError extends NewsFeedState {
  final String message;

  const NewsFeedError({required this.message});

  @override
  List<Object?> get props => [message];
}
