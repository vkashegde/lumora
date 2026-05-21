part of 'movie_detail_cubit.dart';

enum MovieDetailStatus { initial, loading, loaded, error }

class MovieDetailState extends Equatable {
  const MovieDetailState({
    this.status = MovieDetailStatus.initial,
    this.detail,
    this.isBookmarked = false,
    this.error,
  });

  final MovieDetailStatus status;
  final MovieDetail? detail;
  final bool isBookmarked;
  final String? error;

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MovieDetail? detail,
    bool? isBookmarked,
    String? error,
  }) {
    return MovieDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, detail, isBookmarked, error];
}
