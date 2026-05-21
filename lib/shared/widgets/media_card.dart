import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lumora/shared/models/media_item.dart';
import 'package:lumora/shared/widgets/shimmer_loader.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class MediaCard extends StatefulWidget {
  const MediaCard({
    super.key,
    required this.item,
    required this.onTap,
    this.width = 160,
    this.showMeta = true,
  });

  final MediaItem item;
  final VoidCallback onTap;
  final double width;
  final bool showMeta;

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                transform: Matrix4.identity()
                  ..translate(0.0, _hovered ? -4.0 : 0.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (widget.item.posterUrl.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: widget.item.posterUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) =>
                                const ShimmerLoader(),
                            errorWidget: (_, __, ___) => _placeholder(),
                          )
                        else
                          _placeholder(),
                        if (widget.item.voteAverage > 0)
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              color: Colors.black.withValues(alpha: 0.75),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: AppColors.rating,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.item.voteAverage.toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.showMeta) ...[
                const SizedBox(height: 10),
                Text(
                  widget.item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (widget.item.year.isNotEmpty)
                  Text(
                    widget.item.year,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    final colors = context.lumora;
    return ColoredBox(
      color: colors.surfaceElevated,
      child: Icon(Icons.movie_outlined, color: colors.textMuted, size: 40),
    );
  }
}
