import 'package:flutter/material.dart';
import 'package:lumora/shared/models/search_filters.dart';
import 'package:lumora/shared/models/tmdb_genre.dart';
import 'package:lumora/shared/widgets/lumora_button.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({
    super.key,
    required this.initial,
    required this.genres,
    required this.onApply,
  });

  final SearchFilters initial;
  final List<TmdbGenre> genres;
  final ValueChanged<SearchFilters> onApply;

  static Future<void> show(
    BuildContext context, {
    required SearchFilters initial,
    required List<TmdbGenre> genres,
    required ValueChanged<SearchFilters> onApply,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SearchFilterSheet(
        initial: initial,
        genres: genres,
        onApply: onApply,
      ),
    );
  }

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late SearchFilters _draft;

  static const _sortOptions = <String, String>{
    'popularity.desc': 'Popular',
    'vote_average.desc': 'Top rated',
    'release_date.desc': 'Newest',
    'primary_release_date.asc': 'Oldest',
  };

  static const _languages = <String, String>{
    '': 'Any',
    'en': 'English',
    'hi': 'Hindi',
    'es': 'Spanish',
    'fr': 'French',
    'ja': 'Japanese',
    'ko': 'Korean',
  };

  static const _ratings = <double?>[null, 6, 7, 8, 9];

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
  }

  int get _currentYear => DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (_, scrollController) {
        return Padding(
          padding: EdgeInsets.only(bottom: bottom + 16),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'Filters',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        setState(() => _draft = const SearchFilters());
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _sectionTitle('Category'),
                    _categoryRow(),
                    const SizedBox(height: 24),
                    _sectionTitle('Genre'),
                    _genreWrap(),
                    const SizedBox(height: 24),
                    _sectionTitle('Release year'),
                    _yearDropdown(),
                    const SizedBox(height: 24),
                    _sectionTitle('Minimum rating'),
                    _ratingRow(),
                    const SizedBox(height: 24),
                    _sectionTitle('Language'),
                    _languageRow(),
                    const SizedBox(height: 24),
                    _sectionTitle('Sort by'),
                    _sortRow(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: LumoraButton(
                  label: 'Apply filters',
                  onPressed: () {
                    widget.onApply(_draft);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
      ),
    );
  }

  Widget _categoryRow() {
    const options = [
      ('all', 'All'),
      ('movie', 'Movies'),
      ('tv', 'TV'),
      ('person', 'People'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final selected = _draft.mediaType == o.$1;
        return ChoiceChip(
          label: Text(o.$2),
          selected: selected,
          onSelected: (_) => setState(() => _draft = _draft.copyWith(mediaType: o.$1)),
          selectedColor: AppColors.accent.withValues(alpha: 0.25),
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        );
      }).toList(),
    );
  }

  Widget _genreWrap() {
    if (widget.genres.isEmpty) {
      return const Text(
        'Loading genres…',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.genres.map((g) {
        final selected = _draft.genreId == g.id;
        return FilterChip(
          label: Text(g.name),
          selected: selected,
          onSelected: (_) {
            setState(() {
              _draft = _draft.copyWith(
                genreId: selected ? null : g.id,
              );
            });
          },
          selectedColor: AppColors.accent.withValues(alpha: 0.25),
          checkmarkColor: AppColors.accent,
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        );
      }).toList(),
    );
  }

  Widget _yearDropdown() {
    final years = List.generate(50, (i) => _currentYear - i);
    return DropdownButtonFormField<int?>(
      value: _draft.year,
      decoration: const InputDecoration(hintText: 'Any year'),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('Any year')),
        ...years.map(
          (y) => DropdownMenuItem<int?>(value: y, child: Text('$y')),
        ),
      ],
      onChanged: (v) => setState(() => _draft = _draft.copyWith(year: v)),
    );
  }

  Widget _ratingRow() {
    return Wrap(
      spacing: 8,
      children: _ratings.map((r) {
        final label = r == null ? 'Any' : '${r.toInt()}+';
        final selected = _draft.minRating == r;
        return ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) =>
              setState(() => _draft = _draft.copyWith(minRating: r)),
          selectedColor: AppColors.accent.withValues(alpha: 0.25),
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        );
      }).toList(),
    );
  }

  Widget _languageRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _languages.entries.map((e) {
        final lang = e.key.isEmpty ? null : e.key;
        final selected = (_draft.language ?? '') == e.key;
        return FilterChip(
          label: Text(e.value),
          selected: selected,
          onSelected: (_) =>
              setState(() => _draft = _draft.copyWith(language: lang)),
          selectedColor: AppColors.accent.withValues(alpha: 0.25),
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        );
      }).toList(),
    );
  }

  Widget _sortRow() {
    return Column(
      children: _sortOptions.entries.map((e) {
        final selected = _draft.sortBy == e.key;
        return RadioListTile<String>(
          value: e.key,
          groupValue: _draft.sortBy,
          title: Text(e.value),
          activeColor: AppColors.accent,
          onChanged: (v) {
            if (v != null) setState(() => _draft = _draft.copyWith(sortBy: v));
          },
          selected: selected,
          contentPadding: EdgeInsets.zero,
        );
      }).toList(),
    );
  }
}
