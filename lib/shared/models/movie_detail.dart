import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lumora/shared/models/media_item.dart';
part 'movie_detail.freezed.dart';
part 'movie_detail.g.dart';

@freezed
abstract class MovieDetail with _$MovieDetail {
  const factory MovieDetail({
    required int id,
    required String title,
    String? overview,
    @JsonKey(name: 'poster_path') String? posterPath,
    @JsonKey(name: 'backdrop_path') String? backdropPath,
    @JsonKey(name: 'vote_average') @Default(0.0) double voteAverage,
    @JsonKey(name: 'release_date') String? releaseDate,
    @Default(0) int runtime,
    @Default([]) List<Genre> genres,
    @Default([]) List<CastMember> cast,
    @Default([]) List<MediaItem> similar,
    @Default([]) List<MediaItem> recommendations,
    @Default([]) List<Video> videos,
    @JsonKey(name: 'production_companies')
    @Default([])
    List<ProductionCompany> productionCompanies,
    String? tagline,
    String? status,
    @Default(0.0) double popularity,
    @Default(MediaType.movie) MediaType mediaType,
  }) = _MovieDetail;

  factory MovieDetail.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailFromJson(json);
}

@freezed
abstract class Genre with _$Genre {
  const factory Genre({required int id, required String name}) = _Genre;
  factory Genre.fromJson(Map<String, dynamic> json) => _$GenreFromJson(json);
}

@freezed
abstract class CastMember with _$CastMember {
  const factory CastMember({
    required int id,
    required String name,
    String? character,
    @JsonKey(name: 'profile_path') String? profilePath,
    @Default(0) int order,
  }) = _CastMember;
  factory CastMember.fromJson(Map<String, dynamic> json) =>
      _$CastMemberFromJson(json);
}

@freezed
abstract class Video with _$Video {
  const factory Video({
    required String id,
    required String key,
    required String name,
    @Default('YouTube') String site,
    @Default('Trailer') String type,
  }) = _Video;
  factory Video.fromJson(Map<String, dynamic> json) => _$VideoFromJson(json);

  const Video._();

  String get youtubeUrl => 'https://www.youtube.com/watch?v=$key';
}

@freezed
abstract class ProductionCompany with _$ProductionCompany {
  const factory ProductionCompany({
    required int id,
    required String name,
    String? logoPath,
  }) = _ProductionCompany;
  factory ProductionCompany.fromJson(Map<String, dynamic> json) =>
      _$ProductionCompanyFromJson(json);
}
