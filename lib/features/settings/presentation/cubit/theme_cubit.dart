import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/features/profile/data/repositories/profile_repository.dart';
import 'package:lumora/services/analytics/analytics_events.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/services/storage/local_storage.dart';
import 'package:lumora/services/supabase/supabase_service.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(
    this._storage,
    this._profiles,
    this._supabase,
    this._analytics,
  ) : super(const ThemeState()) {
    _loadLocal();
  }

  final LocalStorage _storage;
  final ProfileRepository _profiles;
  final SupabaseService _supabase;
  final AnalyticsService _analytics;

  static const _hiveKey = 'theme_mode';

  void _loadLocal() {
    final rawMode = _storage.themeBox.get(_hiveKey, defaultValue: 'dark');
    final modeName = rawMode is String ? rawMode : 'dark';
    emit(state.copyWith(mode: _parseMode(modeName)));
  }

  ThemeMode _parseMode(String name) =>
      ThemeMode.values.asNameMap()[name] ?? ThemeMode.dark;

  /// Apply theme from Supabase profile (after login / profile load).
  Future<void> syncFromProfile(String userId) async {
    final profile = await _profiles.getProfile(userId);
    final stored = profile?.themeMode;
    if (stored == null || stored.isEmpty) return;

    final mode = _parseMode(stored);
    await _storage.themeBox.put(_hiveKey, mode.name);
    emit(state.copyWith(mode: mode));
  }

  Future<void> toggleTheme() async {
    final next =
        state.mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setTheme(next);
  }

  Future<void> setTheme(ThemeMode mode) async {
    // Emit first so the whole app repaints immediately.
    emit(state.copyWith(mode: mode, isSyncing: true));

    await _storage.themeBox.put(_hiveKey, mode.name);

    final user = _supabase.currentUser;
    if (user != null) {
      await _profiles.updateThemeMode(userId: user.id, themeMode: mode.name);
    }

    emit(state.copyWith(mode: mode, isSyncing: false));

    unawaited(
      _analytics.capture(
        AnalyticsEvents.themeChanged,
        properties: {'theme_mode': mode.name},
      ),
    );
  }
}
