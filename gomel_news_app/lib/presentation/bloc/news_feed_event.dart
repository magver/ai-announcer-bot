part of 'news_feed_bloc.dart';

/// Base event for news feed
abstract class NewsFeedEvent extends Equatable {
  const NewsFeedEvent();

  @override
  List<Object?> get props => [];
}

/// Load news feed event
class LoadNewsFeed extends NewsFeedEvent {
  const LoadNewsFeed();
}

/// Refresh news feed event
class RefreshNewsFeed extends NewsFeedEvent {
  const RefreshNewsFeed();
}

/// Toggle favorite event
class ToggleFavorite extends NewsFeedEvent {
  final String articleId;

  const ToggleFavorite({required this.articleId});

  @override
  List<Object?> get props => [articleId];
}

/// Mark as read event
class MarkAsRead extends NewsFeedEvent {
  final String articleId;

  const MarkAsRead({required this.articleId});

  @override
  List<Object?> get props => [articleId];
}
