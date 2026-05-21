import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:lumora/core/constants/app_constants.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:lumora/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:lumora/theme/app_theme.dart';
import 'package:responsive_framework/responsive_framework.dart';

class LumoraApp extends StatelessWidget {
  const LumoraApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return PostHogWidget(
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<ThemeCubit>()),
          BlocProvider.value(value: getIt<AuthCubit>()),
          BlocProvider.value(value: getIt<BookmarksCubit>()),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          buildWhen: (prev, next) => prev.mode != next.mode,
          builder: (context, themeState) {
            return MaterialApp.router(
              key: ValueKey(themeState.mode),
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: themeState.mode,
              routerConfig: router,
              builder: (context, child) => ResponsiveBreakpoints.builder(
                child: child!,
                breakpoints: const [
                  Breakpoint(start: 0, end: 450, name: MOBILE),
                  Breakpoint(start: 451, end: 800, name: TABLET),
                  Breakpoint(start: 801, end: 1920, name: DESKTOP),
                  Breakpoint(start: 1921, end: double.infinity, name: '4K'),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
