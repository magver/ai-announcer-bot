import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/article.dart';
import '../../domain/repositories/news_repository.dart';

part 'news_feed_state.dart';
part 'news_feed_event.dart';

/// BLoC for managing news feed state
class NewsFeedBloc extends Bloc<NewsFeedEvent, NewsFeedState> {
  final NewsRepository _repository;

  NewsFeedBloc({required NewsRepository repository})
      : _repository = repository,
        super(NewsFeedInitial()) {
    on<LoadNewsFeed>(_onLoadNewsFeed);
    on<RefreshNewsFeed>(_onRefreshNewsFeed);
    on<ToggleFavorite>(_onToggleFavorite);
    on<MarkAsRead>(_onMarkAsRead);
  }

  Future<void> _onLoadNewsFeed(
    LoadNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    emit(NewsFeedLoading());
    
    try {
      final articles = await _repository.getNewsFeed();
      final isOffline = _repository.isOfflineMode();
      
      emit(NewsFeedLoaded(
        articles: articles,
        isOfflineMode: isOffline,
      ));
    } catch (e) {
      emit(NewsFeedError(message: e.toString()));
    }
  }

  Future<void> _onRefreshNewsFeed(
    RefreshNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    if (state is NewsFeedLoaded) {
      final currentState = state as NewsFeedLoaded;
      emit(currentState.copyWith(isRefreshing: true));
      
      try {
        final articles = await _repository.refreshNews();
        final isOffline = _repository.isOfflineMode();
        
        emit(NewsFeedLoaded(
          articles: articles,
          isOfflineMode: isOffline,
          isRefreshing: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(
          isRefreshing: false,
          errorMessage: e.toString(),
        ));
      }
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<NewsFeedState> emit,
  ) async {
    await _repository.toggleFavorite(event.articleId);
    
    if (state is NewsFeedLoaded) {
      final currentState = state as NewsFeedLoaded;
      final updatedArticles = currentState.articles.map((article) {
        if (article.id == event.articleId) {
          return article.copyWith(isFavorite: !article.isFavorite);
        }
        return article;
      }).toList();
      
      emit(currentState.copyWith(articles: updatedArticles));
    }
  }

  Future<void> _onMarkAsRead(
    MarkAsRead event,
    Emitter<NewsFeedState> emit,
  ) async {
    await _repository.markAsRead(event.articleId);
    
    if (state is NewsFeedLoaded) {
      final currentState = state as NewsFeedLoaded;
      final updatedArticles = currentState.articles.map((article) {
        if (article.id == event.articleId) {
          return article.copyWith(isRead: true);
        }
        return article;
      }).toList();
      
      emit(currentState.copyWith(articles: updatedArticles));
    }
  }
}
