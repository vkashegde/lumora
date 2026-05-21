import 'package:lumora/core/utils/map_utils.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/person.dart';

MediaItem? bookmarkToMediaItem(Map<String, dynamic> bookmark) {
  final id = int.tryParse(bookmark['item_id']?.toString() ?? '');
  if (id == null) return null;

  final meta = bookmark['metadata'] is Map
      ? toStringKeyMap(bookmark['metadata'])
      : <String, dynamic>{};

  final mediaTypeName = meta['media_type'] as String? ??
      bookmark['item_type'] as String? ??
      'movie';

  return MediaItem(
    id: id,
    title: meta['title'] as String? ?? 'Unknown',
    posterPath: meta['poster_path'] as String?,
    backdropPath: meta['backdrop_path'] as String?,
    voteAverage: (meta['vote_average'] as num?)?.toDouble() ?? 0,
    mediaType: mediaTypeName == 'tv' ? MediaType.tv : MediaType.movie,
  );
}

Person? bookmarkToPerson(Map<String, dynamic> bookmark) {
  final id = int.tryParse(bookmark['item_id']?.toString() ?? '');
  if (id == null) return null;

  final meta = bookmark['metadata'] is Map
      ? toStringKeyMap(bookmark['metadata'])
      : <String, dynamic>{};

  return Person(
    id: id,
    name: meta['name'] as String? ?? 'Unknown',
    profilePath: meta['profile_path'] as String?,
  );
}
