import 'package:lumora/core/error/exceptions.dart';
import 'package:lumora/core/error/failures.dart';
import 'package:lumora/core/utils/result.dart';
import 'package:lumora/services/tmdb/tmdb_api.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/movie_detail.dart';
import 'package:lumora/shared/models/paginated_media.dart';
import 'package:lumora/shared/models/person.dart';
import 'package:lumora/shared/models/tmdb_genre.dart';

class MovieRepository {
  MovieRepository(this._api);
  final TmdbApi _api;

  Future<Result<PaginatedMedia>> getTrending() => _guard(() => _api.getTrending());

  Future<Result<PaginatedMedia>> getPopular({int page = 1}) =>
      _guard(() => _api.getPopularMovies(page: page));

  Future<Result<PaginatedMedia>> getTopRated({int page = 1}) =>
      _guard(() => _api.getTopRated(page: page));

  Future<Result<PaginatedMedia>> getUpcoming({int page = 1}) =>
      _guard(() => _api.getUpcoming(page: page));

  Future<Result<PaginatedMedia>> discover({
    int page = 1,
    Map<String, dynamic>? filters,
  }) => _guard(() => _api.discover(page: page, filters: filters));

  Future<Result<PaginatedMedia>> discoverTv({
    int page = 1,
    Map<String, dynamic>? filters,
  }) => _guard(() => _api.discoverTv(page: page, filters: filters));

  Future<Result<List<TmdbGenre>>> getMovieGenres() =>
      _guard(() => _api.getMovieGenres());

  Future<Result<List<TmdbGenre>>> getTvGenres() =>
      _guard(() => _api.getTvGenres());

  Future<Result<MovieDetail>> getMovieDetail(int id, MediaType type) => _guard(
        () => type == MediaType.tv
            ? _api.getTvDetails(id)
            : _api.getMovieDetails(id),
      );

  Future<Result<Person>> getPersonDetail(int id) =>
      _guard(() => _api.getPersonDetails(id));

  Future<Result<PaginatedMedia>> searchMovies(String query, {int page = 1}) =>
      _guard(() => _api.searchMovies(query, page: page));

  Future<Result<PaginatedMedia>> searchTv(String query, {int page = 1}) =>
      _guard(() => _api.searchTv(query, page: page));

  Future<Result<List<Person>>> searchPeople(String query) =>
      _guard(() => _api.searchPeople(query));

  Future<Result<List<Person>>> getPopularPeople() =>
      _guard(() => _api.getPopularPeople());

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
