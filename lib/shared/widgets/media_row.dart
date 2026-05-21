import 'package:flutter/material.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/widgets/media_card.dart';

class MediaRow extends StatelessWidget {
  const MediaRow({
    super.key,
    required this.items,
    required this.onItemTap,
    this.cardWidth = 160,
    this.height,
  });

  final List<MediaItem> items;
  final void Function(MediaItem item) onItemTap;
  final double cardWidth;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final rowHeight = height ?? cardWidth * 1.5 + 56;

    return SizedBox(
      height: rowHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final item = items[index];
          return MediaCard(
            item: item,
            width: cardWidth,
            onTap: () => onItemTap(item),
          );
        },
      ),
    );
  }
}
