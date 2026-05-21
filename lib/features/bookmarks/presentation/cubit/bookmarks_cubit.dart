import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/features/bookmarks/data/repositories/bookmark_repository.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/person.dart';

part 'bookmarks_state.dart';

class BookmarksCubit extends Cubit<BookmarksState> {
  BookmarksCubit(this._repository) : super(const BookmarksState());

  final BookmarkRepository _repository;

  /// Loads local cache, then merges bookmarks from Supabase when [userId] is set.
  Future<void> refresh({String? userId}) async {
    emit(state.copyWith(status: BookmarksStatus.loading, error: null));

    try {
      if (userId != null) {
        await _repository.syncFromRemote(userId);
      }

      emit(
        BookmarksState(
          status: BookmarksStatus.loaded,
          movieBookmarks: _repository.getLocalMovieBookmarks(),
          actorBookmarks: _repository.getLocalActorBookmarks(),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: BookmarksStatus.error,
          error: e.toString(),
          movieBookmarks: _repository.getLocalMovieBookmarks(),
          actorBookmarks: _repository.getLocalActorBookmarks(),
        ),
      );
    }
  }

  Future<void> sync(String userId) => refresh(userId: userId);

  void loadLocal() {
    emit(
      BookmarksState(
        status: BookmarksStatus.loaded,
        movieBookmarks: _repository.getLocalMovieBookmarks(),
        actorBookmarks: _repository.getLocalActorBookmarks(),
      ),
    );
  }

  Future<void> toggleMovie(MediaItem item, String? userId) async {
    await _repository.toggleMovieBookmark(item, userId);
    loadLocal();
  }

  Future<void> toggleActor(Person person, String? userId) async {
    await _repository.toggleActorBookmark(person, userId);
    loadLocal();
  }

  bool isMovieBookmarked(int id) => _repository.isMovieBookmarked(id);
  bool isActorBookmarked(int id) => _repository.isActorBookmarked(id);
}
