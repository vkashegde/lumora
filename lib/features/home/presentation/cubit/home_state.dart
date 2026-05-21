part of 'home_cubit.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.trending = const [],
    this.popular = const [],
    this.topRated = const [],
    this.upcoming = const [],
    this.popularActors = const [],
    this.featured,
    this.error,
  });

  final HomeStatus status;
  final List<MediaItem> trending;
  final List<MediaItem> popular;
  final List<MediaItem> topRated;
  final List<MediaItem> upcoming;
  final List<Person> popularActors;
  final MediaItem? featured;
  final String? error;

  HomeState copyWith({
    HomeStatus? status,
    List<MediaItem>? trending,
    List<MediaItem>? popular,
    List<MediaItem>? topRated,
    List<MediaItem>? upcoming,
    List<Person>? popularActors,
    MediaItem? featured,
    String? error,
  }) {
    return HomeState(
      status: status ?? this.status,
      trending: trending ?? this.trending,
      popular: popular ?? this.popular,
      topRated: topRated ?? this.topRated,
      upcoming: upcoming ?? this.upcoming,
      popularActors: popularActors ?? this.popularActors,
      featured: featured ?? this.featured,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        status,
        trending,
        popular,
        topRated,
        upcoming,
        popularActors,
        featured,
        error,
      ];
}
