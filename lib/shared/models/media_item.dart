import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lumora/core/config/app_config.dart';

part 'media_item.freezed.dart';
part 'media_item.g.dart';

@JsonEnum(alwaysCreate: true)
enum MediaType {
  @JsonValue('movie')
  movie,
  @JsonValue('tv')
  tv,
}

@freezed
abstract class MediaItem with _$MediaItem {
  const factory MediaItem({
    required int id,
    required String title,
    String? overview,
    @JsonKey(name: 'poster_path') String? posterPath,
    @JsonKey(name: 'backdrop_path') String? backdropPath,
    @JsonKey(name: 'vote_average') @Default(0.0) double voteAverage,
    @JsonKey(name: 'release_date') String? releaseDate,
    @JsonKey(name: 'genre_ids') @Default([]) List<int> genreIds,
    @JsonKey(name: 'media_type')
    @Default(MediaType.movie)
    MediaType mediaType,
    @Default(false) bool adult,
    @JsonKey(name: 'vote_count') @Default(0) int voteCount,
    @JsonKey(name: 'original_language') String? originalLanguage,
    @Default(0.0) double popularity,
  }) = _MediaItem;

  factory MediaItem.fromJson(Map<String, dynamic> json) =>
      _$MediaItemFromJson(json);

  const MediaItem._();

  String get posterUrl => posterPath != null
      ? '${AppConfig.tmdbImageBaseUrl}/w500$posterPath'
      : '';

  String get backdropUrl => backdropPath != null
      ? '${AppConfig.tmdbImageBaseUrl}/original$backdropPath'
      : posterUrl;

  String get year {
    if (releaseDate == null || releaseDate!.length < 4) return '';
    return releaseDate!.substring(0, 4);
  }
}
