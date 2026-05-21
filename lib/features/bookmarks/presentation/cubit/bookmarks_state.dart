part of 'bookmarks_cubit.dart';

enum BookmarksStatus { initial, loading, loaded, error }

class BookmarksState extends Equatable {
  const BookmarksState({
    this.status = BookmarksStatus.initial,
    this.movieBookmarks = const [],
    this.actorBookmarks = const [],
    this.error,
  });

  final BookmarksStatus status;
  final List<Map<String, dynamic>> movieBookmarks;
  final List<Map<String, dynamic>> actorBookmarks;
  final String? error;

  BookmarksState copyWith({
    BookmarksStatus? status,
    List<Map<String, dynamic>>? movieBookmarks,
    List<Map<String, dynamic>>? actorBookmarks,
    String? error,
  }) {
    return BookmarksState(
      status: status ?? this.status,
      movieBookmarks: movieBookmarks ?? this.movieBookmarks,
      actorBookmarks: actorBookmarks ?? this.actorBookmarks,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, movieBookmarks, actorBookmarks, error];
}
