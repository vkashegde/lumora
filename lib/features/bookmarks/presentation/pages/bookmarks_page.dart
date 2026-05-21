import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:lumora/features/bookmarks/presentation/widgets/bookmarks_grid.dart';
import 'package:lumora/shared/widgets/section_header.dart';
import 'package:lumora/theme/app_colors.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  void _refresh() {
    final auth = getIt<AuthCubit>().state;
    final userId = auth is AuthAuthenticated ? auth.user.id : null;
    getIt<BookmarksCubit>().refresh(userId: userId);
  }

  @override
  Widget build(BuildContext context) {
    final padH = context.isMobile ? 16.0 : 24.0;
    final topPad = context.isMobile ? 20.0 : 32.0;

    return BlocBuilder<BookmarksCubit, BookmarksState>(
      bloc: getIt<BookmarksCubit>(),
      builder: (context, state) {
        final loading = state.status == BookmarksStatus.loading;
        final movies = state.movieBookmarks;
        final actors = state.actorBookmarks;
        final isEmpty = !loading && movies.isEmpty && actors.isEmpty;

        return RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () async => _refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(padH, topPad, padH, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bookmarks',
                        style:
                            Theme.of(context).textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        loading
                            ? 'Loading your saved titles…'
                            : isEmpty
                                ? 'Titles and actors you save appear here'
                                : '${movies.length + actors.length} saved',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyBookmarks(
                    error: state.error,
                    onRefresh: _refresh,
                  ),
                )
              else ...[
                if (loading && movies.isEmpty && actors.isEmpty) ...[
                  const SliverToBoxAdapter(
                    child: BookmarksMediaGrid(bookmarks: [], loading: true),
                  ),
                ],
                if (movies.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SectionHeader(
                      title: 'Movies & TV (${movies.length})',
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: BookmarksMediaGrid(
                      bookmarks: movies,
                      loading: loading && movies.isEmpty,
                    ),
                  ),
                ],
                if (actors.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SectionHeader(title: 'Actors (${actors.length})'),
                  ),
                  SliverToBoxAdapter(
                    child: BookmarksActorGrid(
                      bookmarks: actors,
                      loading: loading && actors.isEmpty,
                    ),
                  ),
                ],
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        );
      },
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks({this.error, required this.onRefresh});

  final String? error;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_outline_rounded,
              size: 64,
              color: AppColors.textMuted.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 20),
            Text(
              'No bookmarks yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              error ??
                  'Tap the bookmark icon on a movie or actor page to save it here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}
