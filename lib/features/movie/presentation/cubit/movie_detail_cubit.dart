import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/core/utils/result.dart';
import 'package:lumora/features/bookmarks/data/repositories/bookmark_repository.dart';
import 'package:lumora/features/home/data/repositories/movie_repository.dart';
import 'package:lumora/services/analytics/analytics_events.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/movie_detail.dart';

part 'movie_detail_state.dart';

class MovieDetailCubit extends Cubit<MovieDetailState> {
  MovieDetailCubit(this._repository, this._bookmarks, this._analytics)
      : super(const MovieDetailState());

  final MovieRepository _repository;
  final BookmarkRepository _bookmarks;
  final AnalyticsService _analytics;

  Future<void> load(int id, MediaType type) async {
    emit(state.copyWith(status: MovieDetailStatus.loading));
    final result = await _repository.getMovieDetail(id, type);
    result.when(
      success: (detail) {
        emit(
          state.copyWith(
            status: MovieDetailStatus.loaded,
            detail: detail,
            isBookmarked: _bookmarks.isMovieBookmarked(id),
          ),
        );
        unawaited(
          _analytics.capture(
            AnalyticsEvents.contentViewed,
            properties: {
              'content_type': type.name,
              'content_id': id,
              'title': detail.title,
            },
          ),
        );
      },
      error: (failure) => emit(
        state.copyWith(
          status: MovieDetailStatus.error,
          error: failure.message,
        ),
      ),
    );
  }

  Future<void> toggleBookmark(MediaItem item, String? userId) async {
    await _bookmarks.toggleMovieBookmark(item, userId);
    emit(state.copyWith(isBookmarked: _bookmarks.isMovieBookmarked(item.id)));
  }
}
