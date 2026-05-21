import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/app/app_shell.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/features/actor/presentation/cubit/actor_detail_cubit.dart';
import 'package:lumora/features/actor/presentation/pages/actor_detail_page.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:lumora/features/auth/presentation/pages/login_page.dart';
import 'package:lumora/features/auth/presentation/pages/signup_page.dart';
import 'package:lumora/features/bookmarks/presentation/pages/bookmarks_page.dart';
import 'package:lumora/features/discover/presentation/pages/discover_page.dart';
import 'package:lumora/features/home/presentation/cubit/home_cubit.dart';
import 'package:lumora/features/home/presentation/pages/home_page.dart';
import 'package:lumora/features/movie/presentation/cubit/movie_detail_cubit.dart';
import 'package:lumora/features/movie/presentation/pages/movie_detail_page.dart';
import 'package:lumora/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:lumora/features/profile/presentation/pages/profile_page.dart';
import 'package:lumora/features/search/presentation/cubit/search_cubit.dart';
import 'package:lumora/features/search/presentation/pages/search_page.dart';
import 'package:lumora/routing/app_routes.dart';
import 'package:lumora/shared/models/media_item.dart';

class AppRouter {
  static GoRouter create(AuthCubit authCubit) {
    return GoRouter(
      initialLocation: AppRoutes.home,
      refreshListenable: _AuthRefresh(authCubit),
      redirect: (context, state) {
        final authState = authCubit.state;
        final isAuth = authState is AuthAuthenticated;
        final isAuthRoute = state.matchedLocation == AppRoutes.login ||
            state.matchedLocation == AppRoutes.signup ||
            state.matchedLocation == AppRoutes.forgotPassword;

        if (!isAuth && !isAuthRoute && _requiresAuth(state.matchedLocation)) {
          return AppRoutes.login;
        }
        if (isAuth && isAuthRoute) return AppRoutes.home;
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.login,
          builder: (_, __) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.signup,
          builder: (_, __) => const SignupPage(),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (_, __) => const ForgotPasswordPage(),
        ),
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => BlocProvider(
                create: (_) => getIt<HomeCubit>()..load(),
                child: const HomePage(),
              ),
            ),
            GoRoute(
              path: AppRoutes.search,
              builder: (_, __) => BlocProvider(
                create: (_) => getIt<SearchCubit>(),
                child: const SearchPage(),
              ),
            ),
            GoRoute(
              path: AppRoutes.discover,
              builder: (_, __) => const DiscoverPage(),
            ),
            GoRoute(
              path: AppRoutes.bookmarks,
              builder: (_, __) => const BookmarksPage(),
            ),
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, __) => BlocProvider(
                create: (_) => getIt<ProfileCubit>(),
                child: const ProfilePage(),
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.movie,
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            final type = state.uri.queryParameters['type'] == 'tv'
                ? MediaType.tv
                : MediaType.movie;
            return BlocProvider(
              create: (_) => getIt<MovieDetailCubit>()..load(id, type),
              child: MovieDetailPage(id: id, mediaType: type),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.actor,
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return BlocProvider(
              create: (_) => getIt<ActorDetailCubit>()..load(id),
              child: ActorDetailPage(id: id),
            );
          },
        ),
      ],
    );
  }

  static bool _requiresAuth(String location) {
    // Allow browsing without auth; protect profile/bookmarks sync
    return location.startsWith(AppRoutes.profile);
  }
}

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this._cubit) {
    _cubit.stream.listen((_) => notifyListeners());
  }
  final AuthCubit _cubit;
}
