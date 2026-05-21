import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/widgets/media_card.dart';
import 'package:lumora/shared/widgets/shimmer_loader.dart';

class SearchResultsGrid extends StatelessWidget {
  const SearchResultsGrid({
    super.key,
    required this.items,
    this.loading = false,
    this.crossAxisCount,
  });

  final List<MediaItem> items;
  final bool loading;
  final int? crossAxisCount;

  int _columns(BuildContext context) {
    if (crossAxisCount != null) return crossAxisCount!;
    return switch (context.deviceLayout) {
      DeviceLayout.mobile => 2,
      DeviceLayout.tablet => 4,
      DeviceLayout.desktop => 6,
    };
  }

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
            crossAxisSpacing: 12,
            childAspectRatio: 0.52,
          ),
          itemCount: cols * 2,
          itemBuilder: (_, __) => const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ShimmerLoader()),
              SizedBox(height: 10),
              ShimmerLoader(height: 14),
              SizedBox(height: 6),
              ShimmerLoader(height: 10, width: 48),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 20,
          crossAxisSpacing: 12,
          childAspectRatio: 0.52,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return LayoutBuilder(
            builder: (context, constraints) {
              return MediaCard(
                item: item,
                width: constraints.maxWidth,
                onTap: () => context.push(
                  '/movie/${item.id}?type=${item.mediaType.name}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}
