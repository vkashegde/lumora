import 'package:flutter/foundation.dart';
import 'package:lumora/core/config/app_config.dart';
import 'package:lumora/core/utils/map_utils.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (!AppConfig.hasSupabase) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
    _initialized = true;
  }

  bool get isAvailable => _initialized;

  SupabaseClient get client {
    if (!_initialized) {
      throw StateError(
        'Supabase is not configured. Add SUPABASE_URL and SUPABASE_ANON_KEY to .env',
      );
    }
    return Supabase.instance.client;
  }

  User? get currentUser => _initialized ? client.auth.currentUser : null;

  Stream<AuthState> get authStateChanges {
    if (!_initialized) return const Stream.empty();
    return client.auth.onAuthStateChange;
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    return client.auth.signUp(
      email: email,
      password: password,
      data: username != null ? {'username': username} : null,
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    if (_initialized) await client.auth.signOut();
  }

  Future<void> resetPassword(String email) =>
      client.auth.resetPasswordForEmail(email);

  /// Returns remote bookmarks, or empty list if table missing / network error.
  Future<List<Map<String, dynamic>>> getBookmarks(String userId) async {
    if (!_initialized) return [];
    try {
      final response = await client
          .from('bookmarks')
          .select()
          .eq('user_id', userId);
      return toMapList(response);
    } on PostgrestException catch (e) {
      _logBookmarkError(e);
      return [];
    } catch (e) {
      _logBookmarkError(e);
      return [];
    }
  }

  /// Returns true when the row was saved remotely.
  Future<bool> addBookmark({
    required String userId,
    required String itemId,
    required String itemType,
    required Map<String, dynamic> metadata,
  }) async {
    if (!_initialized) return false;
    try {
      await client.from('bookmarks').upsert({
        'user_id': userId,
        'item_id': itemId,
        'item_type': itemType,
        'metadata': metadata,
      });
      return true;
    } on PostgrestException catch (e) {
      _logBookmarkError(e);
      return false;
    } catch (e) {
      _logBookmarkError(e);
      return false;
    }
  }

  Future<bool> removeBookmark({
    required String userId,
    required String itemId,
    required String itemType,
  }) async {
    if (!_initialized) return false;
    try {
      await client
          .from('bookmarks')
          .delete()
          .eq('user_id', userId)
          .eq('item_id', itemId)
          .eq('item_type', itemType);
      return true;
    } on PostgrestException catch (e) {
      _logBookmarkError(e);
      return false;
    } catch (e) {
      _logBookmarkError(e);
      return false;
    }
  }

  void _logBookmarkError(Object e) {
    if (kDebugMode) {
      debugPrint('Supabase bookmarks: $e');
    }
  }

  // --- Profiles ----------------------------------------------------------------

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    if (!_initialized) return null;
    try {
      final row = await client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return row == null ? null : toStringKeyMap(row);
    } on PostgrestException catch (e) {
      _logProfileError(e);
      return null;
    } catch (e) {
      _logProfileError(e);
      return null;
    }
  }

  Future<Map<String, dynamic>?> upsertProfile({
    required String userId,
    String? email,
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? themeMode,
  }) async {
    if (!_initialized) return null;
    try {
      final payload = <String, dynamic>{
        'id': userId,
        if (email != null) 'email': email,
        if (username != null) 'username': username,
        if (displayName != null) 'display_name': displayName,
        if (bio != null) 'bio': bio,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (themeMode != null) 'theme_mode': themeMode,
      };
      final row = await client
          .from('profiles')
          .upsert(payload)
          .select()
          .single();
      return toStringKeyMap(row);
    } on PostgrestException catch (e) {
      _logProfileError(e);
      return null;
    } catch (e) {
      _logProfileError(e);
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getProfileInterests(String userId) async {
    if (!_initialized) return [];
    try {
      final rows = await client
          .from('profile_interests')
          .select()
          .eq('user_id', userId)
          .order('weight', ascending: false);
      return toMapList(rows);
    } on PostgrestException catch (e) {
      _logProfileError(e);
      return [];
    } catch (e) {
      _logProfileError(e);
      return [];
    }
  }

  Future<bool> addProfileInterest({
    required String userId,
    required String category,
    required String label,
    String? referenceId,
    double weight = 1,
    String source = 'manual',
  }) async {
    if (!_initialized) return false;
    try {
      await client.from('profile_interests').upsert({
        'user_id': userId,
        'category': category,
        'label': label,
        'reference_id': referenceId,
        'weight': weight,
        'source': source,
      });
      return true;
    } on PostgrestException catch (e) {
      _logProfileError(e);
      return false;
    } catch (e) {
      _logProfileError(e);
      return false;
    }
  }

  Future<bool> removeProfileInterest(String interestId) async {
    if (!_initialized) return false;
    try {
      await client.from('profile_interests').delete().eq('id', interestId);
      return true;
    } on PostgrestException catch (e) {
      _logProfileError(e);
      return false;
    } catch (e) {
      _logProfileError(e);
      return false;
    }
  }

  void _logProfileError(Object e) {
    if (kDebugMode) {
      debugPrint('Supabase profiles: $e');
    }
  }
}
