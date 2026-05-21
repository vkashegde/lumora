import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/features/search/presentation/cubit/search_cubit.dart';
import 'package:lumora/features/search/presentation/widgets/search_filter_sheet.dart';
import 'package:lumora/features/search/presentation/widgets/search_results_grid.dart';
import 'package:lumora/shared/models/person.dart';
import 'package:lumora/shared/models/search_filters.dart';
import 'package:lumora/shared/models/tmdb_genre.dart';
import 'package:lumora/shared/widgets/error_state.dart';
import 'package:lumora/shared/widgets/section_header.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        final cubit = context.read<SearchCubit>();
        final hasQuery = state.query.trim().length >= 2;
        final showResults = hasQuery || state.isBrowseMode;
        final isLoading = state.status == SearchStatus.loading && showResults;
        final padH = context.isMobile ? 16.0 : 24.0;
        final colors = context.lumora;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: colors.background,
                padding: EdgeInsets.fromLTRB(
                  padH,
                  context.isMobile ? 16 : 32,
                  padH,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Search',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Find movies, series, and cast',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 20),
                    _SearchField(
                      controller: _controller,
                      focusNode: _focusNode,
                      onChanged: cubit.updateQuery,
                      onClear: () {
                        _controller.clear();
                        cubit.updateQuery('');
                      },
                      filterCount: state.filters.activeFilterCount,
                      onFilterTap: () => SearchFilterSheet.show(
                        context,
                        initial: state.filters,
                        genres: state.activeGenres,
                        onApply: cubit.updateFilters,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _CategoryBar(
                      mediaType: state.filters.mediaType,
                      onSelect: (type) {
                        cubit.updateFilters(
                          state.filters.copyWith(mediaType: type),
                        );
                      },
                    ),
                    if (state.activeGenres.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _GenreStrip(
                        genres: state.activeGenres,
                        selectedId: state.filters.genreId,
                        onGenreTap: (id) {
                          final next = state.filters.genreId == id
                              ? null
                              : id;
                          cubit.updateFilters(
                            state.filters.copyWith(genreId: next),
                          );
                        },
                      ),
                    ],
                    if (state.filters.hasActiveFilters) ...[
                      const SizedBox(height: 10),
                      _ActiveFilterSummary(
                        filters: state.filters,
                        genres: state.activeGenres,
                        onClear: cubit.resetFilters,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (!showResults && state.history.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: padH),
                  child: Row(
                    children: [
                      Text(
                        'Recent searches',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: cubit.clearHistory,
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(padH, 0, padH, 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.history.map((q) {
                      return ActionChip(
                        avatar: const Icon(Icons.history, size: 18),
                        label: Text(q),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.border),
                        onPressed: () {
                          _controller.text = q;
                          cubit.updateQuery(q);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
            if (!showResults) ...[
              SliverToBoxAdapter(
                child: _ExploreHint(padH: padH),
              ),
            ],
            if (isLoading) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 8, left: padH, right: padH),
                  child: Text(
                    state.isBrowseMode ? 'Browsing…' : 'Searching…',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SearchResultsGrid(items: [], loading: true),
              ),
            ],
            if (state.status == SearchStatus.error && state.error != null)
              SliverToBoxAdapter(
                child: ErrorStateWidget(
                  message: state.error!,
                  onRetry: () {
                    if (hasQuery) {
                      cubit.search(state.query);
                    } else {
                      cubit.browse();
                    }
                  },
                ),
              ),
            if (showResults &&
                !isLoading &&
                state.status == SearchStatus.loaded &&
                state.totalResults == 0)
              SliverToBoxAdapter(
                child: _EmptyResults(
                  query: state.query,
                  isBrowse: state.isBrowseMode,
                ),
              ),
            if (showResults && state.movies.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: state.isBrowseMode ? 'Movies' : 'Movies (${state.movies.length})',
                ),
              ),
              SliverToBoxAdapter(
                child: SearchResultsGrid(items: state.movies),
              ),
            ],
            if (showResults && state.tvShows.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: state.isBrowseMode ? 'TV Series' : 'TV (${state.tvShows.length})',
                ),
              ),
              SliverToBoxAdapter(
                child: SearchResultsGrid(items: state.tvShows),
              ),
            ],
            if (showResults && state.people.isNotEmpty) ...[
              const SliverToBoxAdapter(child: SectionHeader(title: 'Cast & crew')),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: padH),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final person = state.people[index];
                      return _PersonTile(person: person);
                    },
                    childCount: state.people.length,
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.filterCount,
    required this.onFilterTap,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final int filterCount;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lumora;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            style: TextStyle(color: colors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Title, actor, or keyword…',
              filled: true,
              fillColor: colors.surface,
              prefixIcon: Icon(Icons.search_rounded, color: colors.textMuted),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: onClear,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onFilterTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: filterCount > 0 ? AppColors.accent : colors.border,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    color: filterCount > 0
                        ? AppColors.accent
                        : colors.textSecondary,
                  ),
                  if (filterCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$filterCount',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.mediaType,
    required this.onSelect,
  });

  final String mediaType;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = [
      ('all', 'All', Icons.grid_view_rounded),
      ('movie', 'Movies', Icons.movie_outlined),
      ('tv', 'TV', Icons.live_tv_outlined),
      ('person', 'People', Icons.person_outline),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final selected = mediaType == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.$3, size: 16, color: selected ? AppColors.accent : null),
                  const SizedBox(width: 6),
                  Text(item.$2),
                ],
              ),
              selected: selected,
              onSelected: (_) => onSelect(item.$1),
              selectedColor: AppColors.accent.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
              side: BorderSide(
                color: selected ? AppColors.accent : AppColors.border,
              ),
              backgroundColor: AppColors.surface,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _GenreStrip extends StatelessWidget {
  const _GenreStrip({
    required this.genres,
    required this.selectedId,
    required this.onGenreTap,
  });

  final List<TmdbGenre> genres;
  final int? selectedId;
  final ValueChanged<int> onGenreTap;

  @override
  Widget build(BuildContext context) {
    final popular = genres.take(12).toList();

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: popular.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final g = popular[i];
          final selected = selectedId == g.id;
          return FilterChip(
            label: Text(g.name),
            selected: selected,
            onSelected: (_) => onGenreTap(g.id),
            selectedColor: AppColors.accent.withValues(alpha: 0.2),
            checkmarkColor: AppColors.accent,
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: selected ? AppColors.accent : AppColors.border,
            ),
            labelStyle: TextStyle(
              fontSize: 13,
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          );
        },
      ),
    );
  }
}

class _ActiveFilterSummary extends StatelessWidget {
  const _ActiveFilterSummary({
    required this.filters,
    required this.genres,
    required this.onClear,
  });

  final SearchFilters filters;
  final List<TmdbGenre> genres;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final chips = <String>[];
    if (filters.genreId != null) {
      for (final g in genres) {
        if (g.id == filters.genreId) {
          chips.add(g.name);
          break;
        }
      }
    }
    if (filters.year != null) chips.add('${filters.year}');
    if (filters.minRating != null) chips.add('${filters.minRating!.toInt()}+ rating');
    if (filters.language != null && filters.language!.isNotEmpty) {
      chips.add(filters.language!.toUpperCase());
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            chips.isEmpty ? 'Filters active' : chips.join(' · '),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TextButton(
          onPressed: onClear,
          child: const Text('Clear all'),
        ),
      ],
    );
  }
}

class _ExploreHint extends StatelessWidget {
  const _ExploreHint({required this.padH});

  final double padH;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(padH),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(
              Icons.explore_outlined,
              size: 40,
              color: AppColors.textMuted.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 12),
            Text(
              'Discover something new',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Search by title or actor, pick a genre above, or open filters for year, rating, and language.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.query, required this.isBrowse});

  final String query;
  final bool isBrowse;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            isBrowse
                ? 'No titles match these filters'
                : 'No results for "$query"',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Try another keyword or adjust your filters.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.surfaceElevated,
        backgroundImage: person.profileUrl.isNotEmpty
            ? NetworkImage(person.profileUrl)
            : null,
        child: person.profileUrl.isEmpty
            ? const Icon(Icons.person, color: AppColors.textMuted)
            : null,
      ),
      title: Text(
        person.name,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: () => context.push('/actor/${person.id}'),
    );
  }
}
