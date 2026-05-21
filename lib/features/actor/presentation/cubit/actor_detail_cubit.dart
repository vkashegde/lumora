import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/core/utils/result.dart';
import 'package:lumora/features/bookmarks/data/repositories/bookmark_repository.dart';
import 'package:lumora/features/home/data/repositories/movie_repository.dart';
import 'package:lumora/services/analytics/analytics_events.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/shared/models/person.dart';

part 'actor_detail_state.dart';

class ActorDetailCubit extends Cubit<ActorDetailState> {
  ActorDetailCubit(this._repository, this._bookmarks, this._analytics)
      : super(const ActorDetailState());

  final MovieRepository _repository;
  final BookmarkRepository _bookmarks;
  final AnalyticsService _analytics;

  Future<void> load(int id) async {
    emit(state.copyWith(status: ActorDetailStatus.loading));
    final result = await _repository.getPersonDetail(id);
    result.when(
      success: (person) {
        emit(
          state.copyWith(
            status: ActorDetailStatus.loaded,
            person: person,
            isBookmarked: _bookmarks.isActorBookmarked(id),
          ),
        );
        unawaited(
          _analytics.capture(
            AnalyticsEvents.contentViewed,
            properties: {
              'content_type': 'actor',
              'content_id': id,
              'name': person.name,
            },
          ),
        );
      },
      error: (failure) => emit(
        state.copyWith(
          status: ActorDetailStatus.error,
          error: failure.message,
        ),
      ),
    );
  }

  Future<void> toggleBookmark(Person person, String? userId) async {
    await _bookmarks.toggleActorBookmark(person, userId);
    emit(state.copyWith(isBookmarked: _bookmarks.isActorBookmarked(person.id)));
  }
}
