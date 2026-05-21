import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/features/profile/data/repositories/profile_repository.dart';
import 'package:lumora/features/profile/domain/entities/user_profile.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());

  final ProfileRepository _repository;

  Future<void> load({
    required String userId,
    required String email,
    String? username,
  }) async {
    emit(state.copyWith(status: ProfileStatus.loading, error: null));

    try {
      final profile = await _repository.ensureProfile(
        userId: userId,
        email: email,
        username: username,
      );

      if (profile == null) {
        emit(
          state.copyWith(
            status: ProfileStatus.error,
            error: 'Profile unavailable. Run supabase/profiles.sql in your project.',
          ),
        );
        return;
      }

      emit(state.copyWith(status: ProfileStatus.loaded, profile: profile));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          error: e.toString(),
        ),
      );
    }
  }

  Future<void> save({
    required String userId,
    String? username,
    String? displayName,
    String? bio,
  }) async {
    emit(state.copyWith(status: ProfileStatus.saving, error: null));

    try {
      final updated = await _repository.updateProfile(
        userId: userId,
        username: username,
        displayName: displayName,
        bio: bio,
      );

      if (updated == null) {
        emit(
          state.copyWith(
            status: ProfileStatus.error,
            error: 'Could not save profile',
          ),
        );
        return;
      }

      emit(state.copyWith(status: ProfileStatus.loaded, profile: updated));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          error: e.toString(),
        ),
      );
    }
  }

  void clear() => emit(const ProfileState());
}
