import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_filters.freezed.dart';
part 'search_filters.g.dart';

/// [mediaType]: `all` | `movie` | `tv` | `person`
@freezed
abstract class SearchFilters with _$SearchFilters {
  const factory SearchFilters({
    String? query,
    int? genreId,
    int? year,
    double? minRating,
    String? language,
    @Default('popularity.desc') String sortBy,
    @Default('all') String mediaType,
  }) = _SearchFilters;

  factory SearchFilters.fromJson(Map<String, dynamic> json) =>
      _$SearchFiltersFromJson(json);

  const SearchFilters._();

  bool get hasActiveFilters =>
      genreId != null ||
      year != null ||
      minRating != null ||
      (language != null && language!.isNotEmpty) ||
      sortBy != 'popularity.desc';

  int get activeFilterCount {
    var n = 0;
    if (genreId != null) n++;
    if (year != null) n++;
    if (minRating != null) n++;
    if (language != null && language!.isNotEmpty) n++;
    if (sortBy != 'popularity.desc') n++;
    return n;
  }

  Map<String, dynamic> toDiscoverParams() {
    return {
      if (genreId != null) 'with_genres': genreId,
      if (year != null) 'primary_release_year': year,
      if (minRating != null) 'vote_average.gte': minRating,
      if (language != null && language!.isNotEmpty)
        'with_original_language': language,
      'sort_by': sortBy,
    };
  }
}
