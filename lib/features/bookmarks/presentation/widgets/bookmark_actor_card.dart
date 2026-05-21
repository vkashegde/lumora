import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lumora/shared/models/person.dart';
import 'package:lumora/shared/widgets/shimmer_loader.dart';
import 'package:lumora/theme/app_colors.dart';

class BookmarkActorCard extends StatefulWidget {
  const BookmarkActorCard({
    super.key,
    required this.person,
    required this.onTap,
    required this.onRemoveBookmark,
  });

  final Person person;
  final VoidCallback onTap;
  final VoidCallback onRemoveBookmark;

  @override
  State<BookmarkActorCard> createState() => _BookmarkActorCardState();
}

class _BookmarkActorCardState extends State<BookmarkActorCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      if (widget.person.profileUrl.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: widget.person.profileUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const ShimmerLoader(),
                          errorWidget: (_, __, ___) => _placeholder(),
                        )
                      else
                        _placeholder(),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: GestureDetector(
                          onTap: widget.onRemoveBookmark,
                          behavior: HitTestBehavior.opaque,
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(8),
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.bookmark_rounded,
                                size: 22,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.person.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return const ColoredBox(
      color: AppColors.surfaceElevated,
      child: Icon(Icons.person_outline, color: AppColors.textMuted, size: 48),
    );
  }
}
