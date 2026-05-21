import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/features/home/presentation/cubit/home_cubit.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/widgets/error_state.dart';
import 'package:lumora/shared/widgets/featured_hero.dart';
import 'package:lumora/shared/widgets/media_row.dart';
import 'package:lumora/shared/widgets/section_header.dart';
import 'package:lumora/shared/widgets/shimmer_loader.dart';
import 'package:lumora/theme/app_colors.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, MediaItem item) {
    context.push('/movie/${item.id}?type=${item.mediaType.name}');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state.status == HomeStatus.loading && state.trending.isEmpty) {
          return const _HomeSkeleton();
        }

        if (state.status == HomeStatus.error && state.trending.isEmpty) {
          return ErrorStateWidget(
            message: state.error ?? 'Failed to load content',
            onRetry: () => context.read<HomeCubit>().refresh(),
          );
        }

        final cardWidth = context.isDesktop ? 180.0 : 150.0;

        return RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () => context.read<HomeCubit>().refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: FeaturedHero(
                  item: state.featured,
                  onPlay: () {
                    if (state.featured != null) _open(context, state.featured!);
                  },
                  onDetails: () {
                    if (state.featured != null) _open(context, state.featured!);
                  },
                ),
              ),
              if (state.trending.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Trending Today',
                    subtitle: 'Popular movies and series right now',
                  ),
                ),
                SliverToBoxAdapter(
                  child: MediaRow(
                    items: state.trending,
                    cardWidth: cardWidth,
                    onItemTap: (item) => _open(context, item),
                  ),
                ),
              ],
              if (state.popular.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SectionHeader(title: 'Popular')),
                SliverToBoxAdapter(
                  child: MediaRow(
                    items: state.popular,
                    cardWidth: cardWidth,
                    onItemTap: (item) => _open(context, item),
                  ),
                ),
              ],
              if (state.topRated.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SectionHeader(title: 'Top Rated')),
                SliverToBoxAdapter(
                  child: MediaRow(
                    items: state.topRated,
                    cardWidth: cardWidth,
                    onItemTap: (item) => _open(context, item),
                  ),
                ),
              ],
              if (state.upcoming.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: SectionHeader(title: 'Coming Soon'),
                ),
                SliverToBoxAdapter(
                  child: MediaRow(
                    items: state.upcoming,
                    cardWidth: cardWidth,
                    onItemTap: (item) => _open(context, item),
                  ),
                ),
              ],
              if (state.popularActors.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: SectionHeader(title: 'Popular People'),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 108,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: state.popularActors.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 20),
                      itemBuilder: (context, index) {
                        final actor = state.popularActors[index];
                        return GestureDetector(
                          onTap: () => context.push('/actor/${actor.id}'),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 36,
                                backgroundColor: AppColors.surfaceElevated,
                                backgroundImage: actor.profileUrl.isNotEmpty
                                    ? NetworkImage(actor.profileUrl)
                                    : null,
                                child: actor.profileUrl.isEmpty
                                    ? const Icon(Icons.person, color: AppColors.textMuted)
                                    : null,
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: 88,
                                child: Text(
                                  actor.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        );
      },
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        ShimmerLoader(width: double.infinity, height: 420, borderRadius: 0),
        SizedBox(height: 32),
        ShimmerCarousel(),
      ],
    );
  }
}
