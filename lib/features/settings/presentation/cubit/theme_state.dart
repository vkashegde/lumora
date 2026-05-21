part of 'theme_cubit.dart';

class ThemeState extends Equatable {
  const ThemeState({
    this.mode = ThemeMode.dark,
    this.isSyncing = false,
  });

  final ThemeMode mode;
  final bool isSyncing;

  bool get isDark => mode == ThemeMode.dark;

  ThemeState copyWith({
    ThemeMode? mode,
    bool? isSyncing,
  }) {
    return ThemeState(
      mode: mode ?? this.mode,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props => [mode, isSyncing];
}
