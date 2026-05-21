import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/features/home/presentation/cubit/home_cubit.dart';
import 'package:lumora/shared/widgets/error_state.dart';
import 'package:lumora/shared/widgets/media_row.dart';
import 'package:lumora/shared/widgets/section_header.dart';
import 'package:lumora/theme/app_colors.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeCubit>()..load(),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state.status == HomeStatus.loading && state.topRated.isEmpty) {
            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          }

          if (state.status == HomeStatus.error && state.topRated.isEmpty) {
            return ErrorStateWidget(
              message: state.error ?? 'Failed to load discover',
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
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      context.isMobile ? 20 : 40,
                      24,
                      8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Discover',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Curated picks and fresh releases',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.topRated.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(
                      title: 'Critically Acclaimed',
                      subtitle: 'Highest rated on TMDB',
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: MediaRow(
                      items: state.topRated,
                      cardWidth: cardWidth,
                      onItemTap: (item) => context.push(
                        '/movie/${item.id}?type=${item.mediaType.name}',
                      ),
                    ),
                  ),
                ],
                if (state.upcoming.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(title: 'Releasing Soon'),
                  ),
                  SliverToBoxAdapter(
                    child: MediaRow(
                      items: state.upcoming,
                      cardWidth: cardWidth,
                      onItemTap: (item) => context.push(
                        '/movie/${item.id}?type=${item.mediaType.name}',
                      ),
                    ),
                  ),
                ],
                if (state.popular.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(title: 'Crowd Favorites'),
                  ),
                  SliverToBoxAdapter(
                    child: MediaRow(
                      items: state.popular,
                      cardWidth: cardWidth,
                      onItemTap: (item) => context.push(
                        '/movie/${item.id}?type=${item.mediaType.name}',
                      ),
                    ),
                  ),
                ],
                if (state.trending.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(title: 'Trending Now'),
                  ),
                  SliverToBoxAdapter(
                    child: MediaRow(
                      items: state.trending,
                      cardWidth: cardWidth,
                      onItemTap: (item) => context.push(
                        '/movie/${item.id}?type=${item.mediaType.name}',
                      ),
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          );
        },
      ),
    );
  }
}
