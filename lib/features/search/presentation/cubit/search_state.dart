part of 'search_cubit.dart';

enum SearchStatus { initial, loading, loaded, error }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.movies = const [],
    this.tvShows = const [],
    this.people = const [],
    this.history = const [],
    this.filters = const SearchFilters(),
    this.movieGenres = const [],
    this.tvGenres = const [],
    this.error,
  });

  final SearchStatus status;
  final String query;
  final List<MediaItem> movies;
  final List<MediaItem> tvShows;
  final List<Person> people;
  final List<String> history;
  final SearchFilters filters;
  final List<TmdbGenre> movieGenres;
  final List<TmdbGenre> tvGenres;
  final String? error;

  List<TmdbGenre> get activeGenres {
    if (filters.mediaType == 'tv') return tvGenres;
    if (filters.mediaType == 'person') return const [];
    return movieGenres.isNotEmpty ? movieGenres : tvGenres;
  }

  bool get isBrowseMode =>
      query.trim().length < 2 && filters.hasActiveFilters;

  int get totalResults => movies.length + tvShows.length + people.length;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<MediaItem>? movies,
    List<MediaItem>? tvShows,
    List<Person>? people,
    List<String>? history,
    SearchFilters? filters,
    List<TmdbGenre>? movieGenres,
    List<TmdbGenre>? tvGenres,
    String? error,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      movies: movies ?? this.movies,
      tvShows: tvShows ?? this.tvShows,
      people: people ?? this.people,
      history: history ?? this.history,
      filters: filters ?? this.filters,
      movieGenres: movieGenres ?? this.movieGenres,
      tvGenres: tvGenres ?? this.tvGenres,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        status,
        query,
        movies,
        tvShows,
        people,
        history,
        filters,
        movieGenres,
        tvGenres,
        error,
      ];
}
