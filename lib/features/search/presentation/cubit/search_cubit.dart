import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/core/constants/app_constants.dart';
import 'package:lumora/core/utils/debouncer.dart';
import 'package:lumora/core/utils/result.dart';
import 'package:lumora/features/home/data/repositories/movie_repository.dart';
import 'package:lumora/services/analytics/analytics_events.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/services/storage/local_storage.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/person.dart';
import 'package:lumora/shared/models/search_filters.dart';
import 'package:lumora/shared/models/tmdb_genre.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository, this._storage, this._analytics)
      : super(const SearchState()) {
    _loadHistory();
    loadGenres();
  }

  final MovieRepository _repository;
  final LocalStorage _storage;
  final AnalyticsService _analytics;
  final _debouncer = Debouncer(duration: AppConstants.searchDebounce);
  int _searchGeneration = 0;

  Future<void> loadGenres() async {
    final movieResult = await _repository.getMovieGenres();
    movieResult.when(
      success: (genres) => emit(state.copyWith(movieGenres: genres)),
      error: (_) {},
    );
    final tvResult = await _repository.getTvGenres();
    tvResult.when(
      success: (genres) => emit(state.copyWith(tvGenres: genres)),
      error: (_) {},
    );
  }

  void _loadHistory() {
    final raw =
        _storage.searchHistoryBox.get('history', defaultValue: <String>[]);
    final history = raw != null ? List<String>.from(raw) : <String>[];
    emit(state.copyWith(history: history));
  }

  void updateQuery(String query) {
    emit(state.copyWith(query: query, error: null));
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      if (state.filters.hasActiveFilters) {
        _debouncer.run(browse);
      } else {
        emit(
          state.copyWith(
            movies: const [],
            tvShows: const [],
            people: const [],
            status: SearchStatus.initial,
          ),
        );
      }
      return;
    }

    if (trimmed.length < 2) return;
    _debouncer.run(() => search(trimmed));
  }

  void updateFilters(SearchFilters filters) {
    emit(state.copyWith(filters: filters));
    final q = state.query.trim();
    if (q.length >= 2) {
      search(q);
    } else if (filters.hasActiveFilters) {
      browse();
    }
  }

  void resetFilters() {
    updateFilters(const SearchFilters());
  }

  /// Discover titles using filters only (no search text).
  Future<void> browse() async {
    final generation = ++_searchGeneration;
    emit(state.copyWith(status: SearchStatus.loading, error: null));

    try {
      final filters = state.filters;
      final params = filters.toDiscoverParams();
      var movies = <MediaItem>[];
      var tv = <MediaItem>[];

      if (filters.mediaType == 'all' || filters.mediaType == 'movie') {
        final r = await _repository.discover(filters: params);
        r.when(success: (d) => movies = d.results, error: (f) => throw f.message);
      }

      if (generation != _searchGeneration) return;

      if (filters.mediaType == 'all' || filters.mediaType == 'tv') {
        final r = await _repository.discoverTv(filters: params);
        r.when(success: (d) => tv = d.results, error: (f) => throw f.message);
      }

      if (generation != _searchGeneration) return;

      final filteredMovies = _filterByGenre(movies, filters.genreId);
      final filteredTv = _filterByGenre(tv, filters.genreId);

      emit(
        state.copyWith(
          status: SearchStatus.loaded,
          movies: filteredMovies,
          tvShows: filteredTv,
          people: const [],
        ),
      );

      unawaited(
        _analytics.capture(
          AnalyticsEvents.discoverBrowsed,
          properties: {
            'result_count': filteredMovies.length + filteredTv.length,
            'media_type': filters.mediaType,
          },
        ),
      );
    } catch (e) {
      if (generation != _searchGeneration) return;
      emit(state.copyWith(status: SearchStatus.error, error: e.toString()));
    }
  }

  Future<void> search(String query) async {
    final generation = ++_searchGeneration;
    final trimmed = query.trim();
    final filters = state.filters;

    emit(state.copyWith(status: SearchStatus.loading, query: trimmed, error: null));

    try {
      var movies = <MediaItem>[];
      var tv = <MediaItem>[];
      var people = <Person>[];
      String? error;

      final searchMovies = filters.mediaType == 'all' || filters.mediaType == 'movie';
      final searchTv = filters.mediaType == 'all' || filters.mediaType == 'tv';
      final searchPeople =
          filters.mediaType == 'all' || filters.mediaType == 'person';

      if (searchMovies) {
        final r = await _repository.searchMovies(trimmed);
        r.when(
          success: (d) => movies = _applyFilters(d.results, filters),
          error: (f) => error = f.message,
        );
      }

      if (generation != _searchGeneration) return;

      if (searchTv) {
        final r = await _repository.searchTv(trimmed);
        r.when(
          success: (d) => tv = _applyFilters(d.results, filters),
          error: (f) => error ??= f.message,
        );
      }

      if (generation != _searchGeneration) return;

      if (searchPeople) {
        final r = await _repository.searchPeople(trimmed);
        r.when(
          success: (d) => people = d,
          error: (f) => error ??= f.message,
        );
      }

      if (generation != _searchGeneration) return;

      final history = await _persistHistory(trimmed);

      emit(
        SearchState(
          status: SearchStatus.loaded,
          query: trimmed,
          movies: movies,
          tvShows: tv,
          people: people,
          history: history,
          filters: filters,
          movieGenres: state.movieGenres,
          tvGenres: state.tvGenres,
          error: error,
        ),
      );

      unawaited(
        _analytics.capture(
          AnalyticsEvents.searchPerformed,
          properties: {
            'query_length': trimmed.length,
            'result_count': movies.length + tv.length + people.length,
            'media_type': filters.mediaType,
          },
        ),
      );
    } catch (e) {
      if (generation != _searchGeneration) return;
      emit(state.copyWith(status: SearchStatus.error, error: e.toString()));
    }
  }

  List<MediaItem> _applyFilters(List<MediaItem> items, SearchFilters filters) {
    var list = _filterByGenre(items, filters.genreId);
    if (filters.minRating != null) {
      list = list.where((i) => i.voteAverage >= filters.minRating!).toList();
    }
    if (filters.year != null) {
      list = list.where((i) => i.year == filters.year.toString()).toList();
    }
    return list;
  }

  List<MediaItem> _filterByGenre(List<MediaItem> items, int? genreId) {
    if (genreId == null) return items;
    return items.where((i) => i.genreIds.contains(genreId)).toList();
  }

  Future<List<String>> _persistHistory(String query) async {
    final history = [...state.history];
    history.remove(query);
    history.insert(0, query);
    final trimmed = history.take(10).toList();
    try {
      await _storage.searchHistoryBox.put('history', trimmed);
    } catch (_) {}
    return trimmed;
  }

  void clearHistory() async {
    try {
      await _storage.searchHistoryBox.delete('history');
    } catch (_) {}
    emit(state.copyWith(history: []));
  }

  @override
  Future<void> close() {
    _debouncer.dispose();
    return super.close();
  }
}
