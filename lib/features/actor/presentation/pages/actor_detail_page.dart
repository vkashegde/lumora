import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/features/actor/presentation/cubit/actor_detail_cubit.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/widgets/error_state.dart';
import 'package:lumora/shared/widgets/media_row.dart';
import 'package:lumora/shared/widgets/section_header.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class ActorDetailPage extends StatelessWidget {
  const ActorDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActorDetailCubit, ActorDetailState>(
      builder: (context, state) {
        if (state.status == ActorDetailStatus.loading) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        if (state.status == ActorDetailStatus.error || state.person == null) {
          return Scaffold(
            body: ErrorStateWidget(
              message: state.error ?? 'Not found',
              onRetry: () => context.read<ActorDetailCubit>().load(id),
            ),
          );
        }

        final person = state.person!;
        final colors = context.lumora;

        return Scaffold(
          backgroundColor: colors.background,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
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
                      context
                          .read<ActorDetailCubit>()
                          .toggleBookmark(person, userId);
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    person.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  background: person.profileUrl.isNotEmpty
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: person.profileUrl,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                            ColoredBox(color: colors.heroScrim),
                          ],
                        )
                      : ColoredBox(color: colors.surface),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (person.birthday != null)
                        Text(
                          'Born ${person.birthday}${person.placeOfBirth != null ? ' · ${person.placeOfBirth}' : ''}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      const SizedBox(height: 24),
                      Text('Biography',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        person.biography?.isNotEmpty == true
                            ? person.biography!
                            : 'No biography available.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (person.knownFor.isNotEmpty) ...[
                        const SectionHeader(title: 'Known for'),
                        MediaRow(
                          items: person.knownFor
                              .map(
                                (c) => MediaItem(
                                  id: c.id,
                                  title: c.title,
                                  posterPath: c.posterPath,
                                  releaseDate: c.releaseDate,
                                  mediaType: c.mediaType,
                                ),
                              )
                              .toList(),
                          onItemTap: (item) => context.push(
                            '/movie/${item.id}?type=${item.mediaType.name}',
                          ),
                        ),
                      ],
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
