import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String get tmdbApiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  static String get tmdbBaseUrl =>
      dotenv.env['TMDB_BASE_URL'] ?? 'https://api.themoviedb.org/3';
  static String get tmdbImageBaseUrl =>
      dotenv.env['TMDB_IMAGE_BASE_URL'] ?? 'https://image.tmdb.org/t/p';
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static bool get hasTmdb =>
      tmdbApiKey.isNotEmpty &&
      tmdbApiKey != 'placeholder_replace_with_real_key';

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty &&
      !supabaseUrl.contains('placeholder') &&
      supabaseAnonKey.isNotEmpty &&
      !supabaseAnonKey.contains('placeholder');

  static bool get isConfigured => hasTmdb && hasSupabase;

  static String get posthogApiKey => dotenv.env['POSTHOG_API_KEY'] ?? '';
  static String get posthogHost =>
      dotenv.env['POSTHOG_HOST'] ?? 'https://us.i.posthog.com';

  static bool get hasPosthog =>
      posthogApiKey.isNotEmpty &&
      !posthogApiKey.contains('placeholder');

  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
}
