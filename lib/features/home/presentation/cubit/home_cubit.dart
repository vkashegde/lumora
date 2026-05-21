import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/core/utils/result.dart';
import 'package:lumora/features/home/data/repositories/movie_repository.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/person.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final MovieRepository _repository;

  Future<void> load() async {
    if (state.status == HomeStatus.loading) return;
    emit(state.copyWith(status: HomeStatus.loading, error: null));

    final results = await Future.wait([
      _repository.getTrending(),
      _repository.getPopular(),
      _repository.getTopRated(),
      _repository.getUpcoming(),
    ]);

    final trending = results[0];
    final popular = results[1];
    final topRated = results[2];
    final upcoming = results[3];

    String? error;
    List<MediaItem> trendingList = [];
    List<MediaItem> popularList = [];
    List<MediaItem> topRatedList = [];
    List<MediaItem> upcomingList = [];

    trending.when(
      success: (data) => trendingList = data.results,
      error: (f) => error ??= f.message,
    );
    popular.when(
      success: (data) => popularList = data.results,
      error: (f) => error ??= f.message,
    );
    topRated.when(
      success: (data) => topRatedList = data.results,
      error: (f) => error ??= f.message,
    );
    upcoming.when(
      success: (data) => upcomingList = data.results,
      error: (f) => error ??= f.message,
    );

    final actorsResult = await _repository.getPopularPeople();
    List<Person> actors = [];
    actorsResult.when(
      success: (data) => actors = data.take(12).toList(),
      error: (_) {},
    );

    emit(
      state.copyWith(
        status: error != null && trendingList.isEmpty
            ? HomeStatus.error
            : HomeStatus.loaded,
        trending: trendingList,
        popular: popularList,
        topRated: topRatedList,
        upcoming: upcomingList,
        featured: trendingList.isNotEmpty ? trendingList.first : null,
        popularActors: actors,
        error: error,
      ),
    );
  }

  Future<void> refresh() async {
    emit(const HomeState());
    await load();
  }
}
