import 'package:get_it/get_it.dart';
import 'package:lumora/core/network/dio_client.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/bookmarks/data/repositories/bookmark_repository.dart';
import 'package:lumora/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:lumora/features/home/data/repositories/movie_repository.dart';
import 'package:lumora/features/home/presentation/cubit/home_cubit.dart';
import 'package:lumora/features/movie/presentation/cubit/movie_detail_cubit.dart';
import 'package:lumora/features/actor/presentation/cubit/actor_detail_cubit.dart';
import 'package:lumora/features/search/presentation/cubit/search_cubit.dart';
import 'package:lumora/features/profile/data/repositories/profile_repository.dart';
import 'package:lumora/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:lumora/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/services/storage/local_storage.dart';
import 'package:lumora/services/supabase/supabase_service.dart';
import 'package:lumora/services/tmdb/tmdb_api.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Core
  getIt.registerLazySingleton(DioClient.new);
  getIt.registerLazySingleton(() => TmdbApi(getIt()));
  getIt.registerLazySingleton(() => MovieRepository(getIt()));
  getIt.registerLazySingleton(LocalStorage.new);
  getIt.registerLazySingleton(SupabaseService.new);
  getIt.registerLazySingleton(AnalyticsService.new);

  // Repositories
  getIt.registerLazySingleton(
    () => BookmarkRepository(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => ProfileRepository(getIt()));

  // Cubits
  getIt.registerLazySingleton(
    () => ThemeCubit(getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => AuthCubit(getIt(), getIt()));
  getIt.registerFactory(() => HomeCubit(getIt()));
  getIt.registerFactory(() => SearchCubit(getIt(), getIt(), getIt()));
  getIt.registerFactory(() => MovieDetailCubit(getIt(), getIt(), getIt()));
  getIt.registerFactory(() => ActorDetailCubit(getIt(), getIt(), getIt()));
  getIt.registerLazySingleton(() => BookmarksCubit(getIt()));
  getIt.registerFactory(() => ProfileCubit(getIt(), getIt()));
}
