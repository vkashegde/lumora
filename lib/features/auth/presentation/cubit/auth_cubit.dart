import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:lumora/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:lumora/services/analytics/analytics_events.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/services/supabase/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._supabase, this._analytics) : super(const AuthInitial()) {
    _listen();
    _checkSession();
  }

  final SupabaseService _supabase;
  final AnalyticsService _analytics;
  String? _identifiedUserId;

  void _listen() {
    _supabase.authStateChanges.listen((data) {
      final user = data.session?.user;
      if (user != null) {
        emit(AuthAuthenticated(user));
        _identifyUser(user);
        _syncUserData(user.id);
      } else {
        _resetAnalytics();
        emit(const AuthUnauthenticated());
      }
    });
  }

  void _checkSession() {
    final user = _supabase.currentUser;
    if (user != null) {
      emit(AuthAuthenticated(user));
      _identifyUser(user);
      _syncUserData(user.id);
    }
  }

  void _identifyUser(User user) {
    if (_identifiedUserId == user.id) return;
    _identifiedUserId = user.id;
    unawaited(
      _analytics.identify(
        userId: user.id,
        properties: {
          if (user.email != null) 'email': user.email!,
        },
      ),
    );
  }

  void _resetAnalytics() {
    _identifiedUserId = null;
    unawaited(_analytics.reset());
  }

  void _syncUserData(String userId) {
    getIt<ThemeCubit>().syncFromProfile(userId);
    getIt<BookmarksCubit>().refresh(userId: userId);
  }

  Future<void> signIn(String email, String password) async {
    if (!_supabase.isAvailable) {
      emit(const AuthError('Supabase is not configured. Check your .env file.'));
      return;
    }
    emit(const AuthLoading());
    try {
      await _supabase.signIn(email: email, password: password);
      unawaited(
        _analytics.capture(
          AnalyticsEvents.userSignedIn,
          properties: {'method': 'email'},
        ),
      );
    } catch (e) {
      emit(AuthError(e.toString()));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> signUp(String email, String password, String username) async {
    emit(const AuthLoading());
    try {
      await _supabase.signUp(
        email: email,
        password: password,
        username: username,
      );
      unawaited(
        _analytics.capture(
          AnalyticsEvents.userSignedUp,
          properties: {'method': 'email'},
        ),
      );
      emit(const AuthUnauthenticated(message: 'Check your email to confirm.'));
    } catch (e) {
      emit(AuthError(e.toString()));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _supabase.resetPassword(email);
      unawaited(_analytics.capture(AnalyticsEvents.passwordResetRequested));
      emit(const AuthUnauthenticated(message: 'Password reset email sent.'));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> signOut() async {
    await _supabase.signOut();
    unawaited(_analytics.capture(AnalyticsEvents.userSignedOut));
    _resetAnalytics();
    emit(const AuthUnauthenticated());
  }
}
