import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:lumora/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:lumora/app/bloc_observer.dart';
import 'package:lumora/app/lumora_app.dart';
import 'package:lumora/core/config/app_config.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/routing/app_router.dart';
import 'package:lumora/services/analytics/analytics_service.dart';
import 'package:lumora/services/storage/local_storage.dart';
import 'package:lumora/services/supabase/supabase_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  await _bootstrap();
}

Future<void> _bootstrap() async {
  await LocalStorage.init();
  await SupabaseService.initialize();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory(
            (await getTemporaryDirectory()).path,
          ),
  );

  Bloc.observer = LumoraBlocObserver();
  await configureDependencies();
  await getIt<AnalyticsService>().initialize();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  final authCubit = getIt<AuthCubit>();
  final themeCubit = getIt<ThemeCubit>();
  final router = AppRouter.create(authCubit);

  if (authCubit.state is AuthAuthenticated) {
    final userId = (authCubit.state as AuthAuthenticated).user.id;
    unawaited(themeCubit.syncFromProfile(userId));
    unawaited(getIt<BookmarksCubit>().refresh(userId: userId));
  }

  runApp(LumoraApp(router: router));
}
