import 'package:lumora/core/network/dio_client.dart';
import 'package:lumora/core/utils/map_utils.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/movie_detail.dart';
import 'package:lumora/shared/models/paginated_media.dart';
import 'package:lumora/shared/models/person.dart';
import 'package:lumora/shared/models/tmdb_genre.dart';

class TmdbApi {
  TmdbApi(this._client);
  final DioClient _client;

  Future<PaginatedMedia> getTrending({String timeWindow = 'day'}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/trending/all/$timeWindow',
    );
    return _mapTrending(response.data!);
  }

  Future<PaginatedMedia> getPopularMovies({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/popular',
      queryParameters: {'page': page},
    );
    return _mapMovies(response.data!);
  }

  Future<PaginatedMedia> getTopRated({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/top_rated',
      queryParameters: {'page': page},
    );
    return _mapMovies(response.data!);
  }

  Future<PaginatedMedia> getUpcoming({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/upcoming',
      queryParameters: {'page': page},
    );
    return _mapMovies(response.data!);
  }

  Future<PaginatedMedia> discover({
    int page = 1,
    Map<String, dynamic>? filters,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/discover/movie',
      queryParameters: {'page': page, ...?filters},
    );
    return _mapMovies(response.data!);
  }

  Future<PaginatedMedia> discoverTv({
    int page = 1,
    Map<String, dynamic>? filters,
  }) async {
    final params = <String, dynamic>{'page': page, ...?filters};
    if (filters != null && filters.containsKey('primary_release_year')) {
      params['first_air_date_year'] = filters['primary_release_year'];
      params.remove('primary_release_year');
    }
    final response = await _client.get<Map<String, dynamic>>(
      '/discover/tv',
      queryParameters: params,
    );
    return _mapTv(response.data!);
  }

  Future<List<TmdbGenre>> getMovieGenres() async {
    final response = await _client.get<Map<String, dynamic>>('/genre/movie/list');
    final list = response.data!['genres'] as List<dynamic>;
    return list
        .map((e) => TmdbGenre.fromJson(toStringKeyMap(e)))
        .toList();
  }

  Future<List<TmdbGenre>> getTvGenres() async {
    final response = await _client.get<Map<String, dynamic>>('/genre/tv/list');
    final list = response.data!['genres'] as List<dynamic>;
    return list
        .map((e) => TmdbGenre.fromJson(toStringKeyMap(e)))
        .toList();
  }

  Future<PaginatedMedia> searchMovies(String query, {int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/search/movie',
      queryParameters: {'query': query, 'page': page},
    );
    return _mapMovies(response.data!);
  }

  Future<PaginatedMedia> searchTv(String query, {int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/search/tv',
      queryParameters: {'query': query, 'page': page},
    );
    return _mapTv(response.data!);
  }

  Future<List<Person>> getPopularPeople({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/person/popular',
      queryParameters: {'page': page},
    );
    final results = response.data!['results'] as List<dynamic>;
    return results
        .map((e) => Person.fromJson(_normalizePerson(toStringKeyMap(e))))
        .toList();
  }

  Future<List<Person>> searchPeople(String query) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/search/person',
      queryParameters: {'query': query},
    );
    final results = response.data!['results'] as List<dynamic>;
    return results
        .map((e) => Person.fromJson(_normalizePerson(toStringKeyMap(e))))
        .toList();
  }

  Future<MovieDetail> getMovieDetails(int id) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/$id',
      queryParameters: {
        'append_to_response': 'credits,videos,similar,recommendations',
      },
    );
    return _parseMovieDetail(response.data!);
  }

  Future<MovieDetail> getTvDetails(int id) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/tv/$id',
      queryParameters: {
        'append_to_response': 'credits,videos,similar,recommendations',
      },
    );
    return _parseTvDetail(response.data!);
  }

  Future<Person> getPersonDetails(int id) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/person/$id',
      queryParameters: {'append_to_response': 'combined_credits'},
    );
    return _parsePerson(response.data!);
  }

  PaginatedMedia _mapTrending(Map<String, dynamic> json) {
    final results = (json['results'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .where((e) {
          final type = e['media_type'] as String?;
          return type == 'movie' || type == 'tv';
        })
        .map(_parseMediaItem)
        .toList();

    return PaginatedMedia(
      page: json['page'] as int? ?? 1,
      results: results,
      totalPages: json['total_pages'] as int? ?? 0,
      totalResults: json['total_results'] as int? ?? 0,
    );
  }

  MediaItem _parseMediaItem(Map<String, dynamic> e) {
    final map = toStringKeyMap(e);
    final type = map['media_type'] as String? ?? 'movie';
    return MediaItem.fromJson({
      ...map,
      'media_type': type,
      'title': map['title'] ?? map['name'] ?? 'Untitled',
      'release_date': map['release_date'] ?? map['first_air_date'],
    });
  }

  PaginatedMedia _mapMovies(Map<String, dynamic> json) {
    final results = (json['results'] as List<dynamic>? ?? [])
        .map((e) => _parseMediaItem({
              ...(e as Map<String, dynamic>),
              'media_type': 'movie',
            }))
        .toList();
    return PaginatedMedia(
      page: json['page'] as int? ?? 1,
      results: results,
      totalPages: json['total_pages'] as int? ?? 0,
      totalResults: json['total_results'] as int? ?? 0,
    );
  }

  PaginatedMedia _mapTv(Map<String, dynamic> json) {
    final results = (json['results'] as List<dynamic>? ?? [])
        .map((e) => _parseMediaItem({
              ...(e as Map<String, dynamic>),
              'media_type': 'tv',
            }))
        .toList();
    return PaginatedMedia(
      page: json['page'] as int? ?? 1,
      results: results,
      totalPages: json['total_pages'] as int? ?? 0,
      totalResults: json['total_results'] as int? ?? 0,
    );
  }

  Map<String, dynamic> _normalizePerson(Map<String, dynamic> json) {
    final map = toStringKeyMap(json);
    return {...map, 'name': map['name'] ?? 'Unknown'};
  }

  MovieDetail _parseMovieDetail(Map<String, dynamic> json) {
    final credits = json['credits'] as Map<String, dynamic>?;
    final cast = credits?['cast'] as List<dynamic>? ?? [];
    final videos = json['videos'] as Map<String, dynamic>?;
    final videoList = videos?['results'] as List<dynamic>? ?? [];
    final similar = json['similar'] as Map<String, dynamic>?;
    final recommendations = json['recommendations'] as Map<String, dynamic>?;

    return MovieDetail(
      id: json['id'] as int,
      title: json['title'] as String? ?? json['name'] as String? ?? '',
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      releaseDate: json['release_date'] as String?,
      runtime: json['runtime'] as int? ?? 0,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => Genre.fromJson(g as Map<String, dynamic>))
              .toList() ??
          [],
      cast: cast
          .take(15)
          .map((c) => CastMember.fromJson({
                ...(c as Map<String, dynamic>),
                'name': (c)['name'] ?? 'Unknown',
              }))
          .toList(),
      videos: videoList
          .where((v) => (v as Map)['site'] == 'YouTube')
          .map((v) => Video.fromJson(v as Map<String, dynamic>))
          .toList(),
      similar: _extractMedia(similar),
      recommendations: _extractMedia(recommendations),
      productionCompanies:
          (json['production_companies'] as List<dynamic>?)
              ?.map(
                (c) =>
                    ProductionCompany.fromJson(c as Map<String, dynamic>),
              )
              .toList() ??
          [],
      tagline: json['tagline'] as String?,
      status: json['status'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
      mediaType: MediaType.movie,
    );
  }

  MovieDetail _parseTvDetail(Map<String, dynamic> json) {
    final detail = _parseMovieDetail({
      ...json,
      'title': json['name'],
      'release_date': json['first_air_date'],
      'runtime': (json['episode_run_time'] as List<dynamic>?)?.firstOrNull,
    });
    return detail.copyWith(mediaType: MediaType.tv);
  }

  Person _parsePerson(Map<String, dynamic> json) {
    final credits = json['combined_credits'] as Map<String, dynamic>?;
    final cast = credits?['cast'] as List<dynamic>? ?? [];
    final knownFor = cast
        .take(10)
        .map(
          (c) => PersonCredit(
            id: c['id'] as int,
            title: c['title'] as String? ?? c['name'] as String? ?? '',
            posterPath: c['poster_path'] as String?,
            character: c['character'] as String?,
            releaseDate:
                c['release_date'] as String? ?? c['first_air_date'] as String?,
            mediaType: c['media_type'] == 'tv' ? MediaType.tv : MediaType.movie,
          ),
        )
        .toList();

    return Person(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      profilePath: json['profile_path'] as String?,
      biography: json['biography'] as String?,
      birthday: json['birthday'] as String?,
      placeOfBirth: json['place_of_birth'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
      alsoKnownAs: (json['also_known_as'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      homepage: json['homepage'] as String?,
      gender: json['gender'] as int? ?? 0,
      knownFor: knownFor,
    );
  }

  List<MediaItem> _extractMedia(Map<String, dynamic>? data) {
    if (data == null) return [];
    return (data['results'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(_parseMediaItem)
            .toList() ??
        [];
  }
}
