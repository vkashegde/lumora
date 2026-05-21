import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:lumora/features/bookmarks/presentation/utils/bookmark_mapper.dart';
import 'package:lumora/features/bookmarks/presentation/widgets/bookmark_actor_card.dart';
import 'package:lumora/features/bookmarks/presentation/widgets/bookmark_media_card.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/models/person.dart';
import 'package:lumora/shared/widgets/shimmer_loader.dart';

class BookmarksMediaGrid extends StatelessWidget {
  const BookmarksMediaGrid({
    super.key,
    required this.bookmarks,
    this.loading = false,
  });

  final List<Map<String, dynamic>> bookmarks;
  final bool loading;

  int _columns(BuildContext context) => switch (context.deviceLayout) {
        DeviceLayout.mobile => 2,
        DeviceLayout.tablet => 4,
        DeviceLayout.desktop => 5,
      };

  @override
  Widget build(BuildContext context) {
    final cols = _columns(context);
    final pad = context.isMobile ? 16.0 : 24.0;

    if (loading) {
      return _shimmerGrid(cols, pad);
    }

    final items = bookmarks
        .map(bookmarkToMediaItem)
        .whereType()
        .toList();

    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 20,
          crossAxisSpacing: 16,
          childAspectRatio: 0.52,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return BookmarkMediaCard(
            item: item,
            onTap: () => context.push(
              '/movie/${item.id}?type=${item.mediaType.name}',
            ),
            onRemoveBookmark: () => _removeMovie(context, item),
          );
        },
      ),
    );
  }

  void _removeMovie(BuildContext context, MediaItem item) {
    final auth = getIt<AuthCubit>().state;
    final userId = auth is AuthAuthenticated ? auth.user.id : null;
    getIt<BookmarksCubit>().toggleMovie(item, userId);
  }

  Widget _shimmerGrid(int cols, double pad) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 20,
          crossAxisSpacing: 16,
          childAspectRatio: 0.52,
        ),
        itemCount: cols * 2,
        itemBuilder: (_, __) => const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ShimmerLoader()),
            SizedBox(height: 10),
            ShimmerLoader(height: 14),
          ],
        ),
      ),
    );
  }
}

class BookmarksActorGrid extends StatelessWidget {
  const BookmarksActorGrid({
    super.key,
    required this.bookmarks,
    this.loading = false,
  });

  final List<Map<String, dynamic>> bookmarks;
  final bool loading;

  int _columns(BuildContext context) => switch (context.deviceLayout) {
        DeviceLayout.mobile => 2,
        DeviceLayout.tablet => 4,
        DeviceLayout.desktop => 5,
      };

  @override
  Widget build(BuildContext context) {
    final cols = _columns(context);
    final pad = context.isMobile ? 16.0 : 24.0;

    if (loading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: pad),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 20,
            crossAxisSpacing: 16,
            childAspectRatio: 0.52,
          ),
          itemCount: cols * 2,
          itemBuilder: (_, __) => const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ShimmerLoader()),
              SizedBox(height: 10),
              ShimmerLoader(height: 14),
            ],
          ),
        ),
      );
    }

    final people = bookmarks.map(bookmarkToPerson).whereType().toList();
    if (people.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 20,
          crossAxisSpacing: 16,
          childAspectRatio: 0.52,
        ),
        itemCount: people.length,
        itemBuilder: (context, index) {
          final person = people[index];
          return BookmarkActorCard(
            person: person,
            onTap: () => context.push('/actor/${person.id}'),
            onRemoveBookmark: () => _removeActor(context, person),
          );
        },
      ),
    );
  }

  void _removeActor(BuildContext context, Person person) {
    final auth = getIt<AuthCubit>().state;
    final userId = auth is AuthAuthenticated ? auth.user.id : null;
    getIt<BookmarksCubit>().toggleActor(person, userId);
  }
}
