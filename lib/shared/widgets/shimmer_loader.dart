import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class ShimmerLoader extends StatelessWidget {
  const ShimmerLoader({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
  });

  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.lumora;
    return Shimmer.fromColors(
      baseColor: colors.surfaceElevated,
      highlightColor: colors.surfaceHover,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class ShimmerCarousel extends StatelessWidget {
  const ShimmerCarousel({super.key, this.itemWidth = 160});

  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: itemWidth * 1.5 + 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (_, __) => ShimmerLoader(
          width: itemWidth,
          height: itemWidth * 1.5,
        ),
      ),
    );
  }
}
