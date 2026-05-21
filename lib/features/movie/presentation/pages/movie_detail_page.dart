import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/config/app_config.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/movie/presentation/cubit/movie_detail_cubit.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/widgets/error_state.dart';
import 'package:lumora/shared/widgets/media_row.dart';
import 'package:lumora/shared/widgets/section_header.dart';
import 'package:lumora/shared/widgets/shimmer_loader.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class MovieDetailPage extends StatelessWidget {
  const MovieDetailPage({
    super.key,
    required this.id,
    required this.mediaType,
  });

  final int id;
  final MediaType mediaType;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieDetailCubit, MovieDetailState>(
      builder: (context, state) {
        if (state.status == MovieDetailStatus.loading) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: const Center(
              child: ShimmerLoader(width: double.infinity, height: 280),
            ),
          );
        }

        if (state.status == MovieDetailStatus.error || state.detail == null) {
          return Scaffold(
            body: ErrorStateWidget(
              message: state.error ?? 'Not found',
              onRetry: () => context.read<MovieDetailCubit>().load(id, mediaType),
            ),
          );
        }

        final detail = state.detail!;
        final imageBase = AppConfig.tmdbImageBaseUrl;
        final colors = context.lumora;

        return Scaffold(
          backgroundColor: colors.background,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 360,
                pinned: true,
                backgroundColor: colors.background,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      state.isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      color: state.isBookmarked ? AppColors.accent : null,
                    ),
                    onPressed: () {
                      final auth = getIt<AuthCubit>().state;
                      final userId =
                          auth is AuthAuthenticated ? auth.user.id : null;
                      context.read<MovieDetailCubit>().toggleBookmark(
                            MediaItem(
                              id: detail.id,
                              title: detail.title,
                              posterPath: detail.posterPath,
                              backdropPath: detail.backdropPath,
                              voteAverage: detail.voteAverage,
                              mediaType: detail.mediaType,
                            ),
                            userId,
                          );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (detail.backdropPath != null)
                        CachedNetworkImage(
                          imageUrl: '$imageBase/original${detail.backdropPath}',
                          fit: BoxFit.cover,
                        )
                      else
                        ColoredBox(color: colors.surface),
                      ColoredBox(color: colors.heroScrim),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (detail.posterPath != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: '$imageBase/w342${detail.posterPath}',
                                width: 120,
                                height: 180,
                                fit: BoxFit.cover,
                              ),
                            ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.title,
                                  style:
                                      Theme.of(context).textTheme.headlineLarge,
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (detail.voteAverage > 0)
                                      _MetaChip(
                                        icon: Icons.star_rounded,
                                        label: detail.voteAverage.toStringAsFixed(1),
                                        iconColor: AppColors.rating,
                                      ),
                                    if (detail.runtime > 0)
                                      _MetaChip(
                                        icon: Icons.schedule_rounded,
                                        label: '${detail.runtime} min',
                                      ),
                                    if (detail.releaseDate != null &&
                                        detail.releaseDate!.length >= 4)
                                      _MetaChip(
                                        icon: Icons.calendar_today_outlined,
                                        label: detail.releaseDate!.substring(0, 4),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 6,
                                  children: detail.genres
                                      .map(
                                        (g) => Chip(
                                          label: Text(g.name),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text('Overview',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        detail.overview ?? 'No overview available.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (detail.cast.isNotEmpty) ...[
                        const SizedBox(height: 32),
                        Text('Cast',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: detail.cast.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 16),
                            itemBuilder: (context, index) {
                              final member = detail.cast[index];
                              return GestureDetector(
                                onTap: () =>
                                    context.push('/actor/${member.id}'),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 32,
                                      backgroundColor: colors.surfaceElevated,
                                      backgroundImage: member.profilePath != null
                                          ? NetworkImage(
                                              '$imageBase/w185${member.profilePath}',
                                            )
                                          : null,
                                      child: member.profilePath == null
                                          ? Icon(Icons.person,
                                              color: colors.textMuted)
                                          : null,
                                    ),
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      width: 72,
                                      child: Text(
                                        member.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      if (detail.similar.isNotEmpty) ...[
                        const SectionHeader(title: 'Similar'),
                        MediaRow(
                          items: detail.similar,
                          onItemTap: (item) => context.pushReplacement(
                            '/movie/${item.id}?type=${item.mediaType.name}',
                          ),
                        ),
                      ],
                      if (detail.recommendations.isNotEmpty) ...[
                        const SectionHeader(title: 'More like this'),
                        MediaRow(
                          items: detail.recommendations,
                          onItemTap: (item) => context.pushReplacement(
                            '/movie/${item.id}?type=${item.mediaType.name}',
                          ),
                        ),
                      ],
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.lumora;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor ?? colors.textSecondary),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
