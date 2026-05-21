import 'dart:async';

import 'package:lumora/core/utils/map_utils.dart';
import 'package:lumora/services/analytics/analytics_events.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/services/storage/local_storage.dart';
import 'package:lumora/services/supabase/supabase_service.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/person.dart';

class BookmarkRepository {
  BookmarkRepository(this._supabase, this._storage, this._analytics);
  final SupabaseService _supabase;
  final LocalStorage _storage;
  final AnalyticsService _analytics;

  static const _moviesKey = 'movie_bookmarks';
  static const _actorsKey = 'actor_bookmarks';

  List<Map<String, dynamic>> getLocalMovieBookmarks() {
    final data = _storage.bookmarksBox.get(_moviesKey);
    return toMapList(data);
  }

  List<Map<String, dynamic>> getLocalActorBookmarks() {
    final data = _storage.bookmarksBox.get(_actorsKey);
    return toMapList(data);
  }

  /// Normalizes a Supabase row into the shape the UI expects.
  Map<String, dynamic> _normalizeRow(Map<String, dynamic> row) {
    final map = toStringKeyMap(row);
    final metadata = map['metadata'];
    return {
      'item_id': map['item_id']?.toString() ?? '',
      'item_type': map['item_type']?.toString() ?? 'movie',
      'metadata': metadata is Map ? toStringKeyMap(metadata) : <String, dynamic>{},
    };
  }

  Future<void> toggleMovieBookmark(MediaItem item, String? userId) async {
    final bookmarks = getLocalMovieBookmarks();
    final id = item.id.toString();
    final exists = bookmarks.any((b) => b['item_id'] == id);

    if (exists) {
      bookmarks.removeWhere((b) => b['item_id'] == id);
      await _storage.bookmarksBox.put(_moviesKey, bookmarks);
      if (userId != null) {
        await _supabase.removeBookmark(
          userId: userId,
          itemId: id,
          itemType: 'movie',
        );
      }
      unawaited(
        _analytics.capture(
          AnalyticsEvents.bookmarkRemoved,
          properties: {
            'item_type': 'movie',
            'item_id': id,
            'title': item.title,
          },
        ),
      );
    } else {
      final entry = {
        'item_id': id,
        'item_type': 'movie',
        'metadata': {
          'title': item.title,
          'poster_path': item.posterPath,
          'backdrop_path': item.backdropPath,
          'vote_average': item.voteAverage,
          'media_type': item.mediaType.name,
        },
      };
      bookmarks.add(entry);
      await _storage.bookmarksBox.put(_moviesKey, bookmarks);
      if (userId != null) {
        await _supabase.addBookmark(
          userId: userId,
          itemId: id,
          itemType: 'movie',
          metadata: toStringKeyMap(entry['metadata']),
        );
      }
      unawaited(
        _analytics.capture(
          AnalyticsEvents.bookmarkAdded,
          properties: {
            'item_type': item.mediaType.name,
            'item_id': id,
            'title': item.title,
          },
        ),
      );
    }
  }

  Future<void> toggleActorBookmark(Person person, String? userId) async {
    final bookmarks = getLocalActorBookmarks();
    final id = person.id.toString();
    final exists = bookmarks.any((b) => b['item_id'] == id);

    if (exists) {
      bookmarks.removeWhere((b) => b['item_id'] == id);
      await _storage.bookmarksBox.put(_actorsKey, bookmarks);
      if (userId != null) {
        await _supabase.removeBookmark(
          userId: userId,
          itemId: id,
          itemType: 'actor',
        );
      }
      unawaited(
        _analytics.capture(
          AnalyticsEvents.bookmarkRemoved,
          properties: {
            'item_type': 'actor',
            'item_id': id,
            'name': person.name,
          },
        ),
      );
    } else {
      final entry = {
        'item_id': id,
        'item_type': 'actor',
        'metadata': {
          'name': person.name,
          'profile_path': person.profilePath,
        },
      };
      bookmarks.add(entry);
      await _storage.bookmarksBox.put(_actorsKey, bookmarks);
      if (userId != null) {
        await _supabase.addBookmark(
          userId: userId,
          itemId: id,
          itemType: 'actor',
          metadata: toStringKeyMap(entry['metadata']),
        );
      }
      unawaited(
        _analytics.capture(
          AnalyticsEvents.bookmarkAdded,
          properties: {
            'item_type': 'actor',
            'item_id': id,
            'name': person.name,
          },
        ),
      );
    }
  }

  bool isMovieBookmarked(int id) =>
      getLocalMovieBookmarks().any((b) => b['item_id'] == id.toString());

  bool isActorBookmarked(int id) =>
      getLocalActorBookmarks().any((b) => b['item_id'] == id.toString());

  Future<void> syncFromRemote(String userId) async {
    final remote = await _supabase.getBookmarks(userId);

    final movies = remote
        .map(_normalizeRow)
        .where((b) {
          final type = b['item_type'] as String;
          return type == 'movie' || type == 'tv';
        })
        .toList();

    final actors = remote
        .map(_normalizeRow)
        .where((b) => b['item_type'] == 'actor')
        .toList();

    // Always write so local cache matches server (including empty lists).
    await _storage.bookmarksBox.put(_moviesKey, movies);
    await _storage.bookmarksBox.put(_actorsKey, actors);
  }
}
