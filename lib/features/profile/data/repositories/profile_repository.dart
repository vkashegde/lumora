import 'package:lumora/features/profile/domain/entities/user_profile.dart';
import 'package:lumora/services/supabase/supabase_service.dart';

class ProfileRepository {
  ProfileRepository(this._supabase);
  final SupabaseService _supabase;

  Future<UserProfile?> getProfile(String userId) async {
    final row = await _supabase.getProfile(userId);
    if (row == null) return null;

    final interestRows = await _supabase.getProfileInterests(userId);
    final profile = UserProfile.fromJson(row);
    return profile.copyWith(
      interests: interestRows
          .map((e) => ProfileInterest.fromJson(e))
          .toList(),
    );
  }

  Future<UserProfile?> ensureProfile({
    required String userId,
    required String email,
    String? username,
  }) async {
    var profile = await getProfile(userId);
    if (profile != null) return profile;

    final created = await _supabase.upsertProfile(
      userId: userId,
      email: email,
      username: username,
      displayName: username,
    );
    if (created == null) return null;
    return UserProfile.fromJson(created);
  }

  Future<UserProfile?> updateProfile({
    required String userId,
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    final updated = await _supabase.upsertProfile(
      userId: userId,
      username: username,
      displayName: displayName,
      bio: bio,
      avatarUrl: avatarUrl,
    );
    if (updated == null) return null;
    final interestRows = await _supabase.getProfileInterests(userId);
    return UserProfile.fromJson(updated).copyWith(
      interests: interestRows
          .map((e) => ProfileInterest.fromJson(e))
          .toList(),
    );
  }

  Future<bool> addInterest({
    required String userId,
    required String category,
    required String label,
    String? referenceId,
    double weight = 1,
    String source = 'manual',
  }) =>
      _supabase.addProfileInterest(
        userId: userId,
        category: category,
        label: label,
        referenceId: referenceId,
        weight: weight,
        source: source,
      );

  Future<bool> removeInterest(String interestId) =>
      _supabase.removeProfileInterest(interestId);

  Future<bool> updateThemeMode({
    required String userId,
    required String themeMode,
  }) async {
    final updated = await _supabase.upsertProfile(
      userId: userId,
      themeMode: themeMode,
    );
    return updated != null;
  }
}
