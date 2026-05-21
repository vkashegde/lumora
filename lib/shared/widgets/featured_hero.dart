import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/widgets/lumora_button.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class FeaturedHero extends StatelessWidget {
  const FeaturedHero({
    super.key,
    required this.item,
    required this.onPlay,
    required this.onDetails,
  });

  final MediaItem? item;
  final VoidCallback onPlay;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final height = context.isDesktop ? 72.0 : context.isTablet ? 64.0 : 58.0;

    if (item == null) {
      return SizedBox(
        height: height * 8,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final colors = context.lumora;

    return SizedBox(
      height: height * 8,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item!.backdropUrl.isNotEmpty)
            CachedNetworkImage(
              imageUrl: item!.backdropUrl,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            )
          else
            ColoredBox(color: colors.surface),
          ColoredBox(color: colors.heroScrim),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 120,
            child: ColoredBox(color: colors.background),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              context.isDesktop ? 48 : 24,
              24,
              40,
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: context.isDesktop ? 640 : 480,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FEATURED',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.accent,
                            letterSpacing: 2,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item!.title,
                      style: Theme.of(context).textTheme.displayMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    if (item!.overview != null && item!.overview!.isNotEmpty)
                      Text(
                        item!.overview!,
                        maxLines: context.isMobile ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        LumoraButton(
                          label: 'Play',
                          icon: Icons.play_arrow_rounded,
                          onPressed: onPlay,
                        ),
                        LumoraButton(
                          label: 'Details',
                          icon: Icons.info_outline_rounded,
                          variant: LumoraButtonVariant.secondary,
                          onPressed: onDetails,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
