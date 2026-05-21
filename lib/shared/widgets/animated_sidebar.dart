import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/routing/app_routes.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class SidebarItem {
  const SidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
}

class AnimatedSidebar extends StatefulWidget {
  const AnimatedSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.collapsed = false,
    this.onToggleCollapse,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final bool collapsed;
  final VoidCallback? onToggleCollapse;

  static const items = [
    SidebarItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      route: AppRoutes.home,
    ),
    SidebarItem(
      icon: Icons.search_outlined,
      activeIcon: Icons.search_rounded,
      label: 'Search',
      route: AppRoutes.search,
    ),
    SidebarItem(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Discover',
      route: AppRoutes.discover,
    ),
    SidebarItem(
      icon: Icons.bookmark_outline_rounded,
      activeIcon: Icons.bookmark_rounded,
      label: 'Bookmarks',
      route: AppRoutes.bookmarks,
    ),
    SidebarItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
      route: AppRoutes.profile,
    ),
  ];

  @override
  State<AnimatedSidebar> createState() => _AnimatedSidebarState();
}

class _AnimatedSidebarState extends State<AnimatedSidebar> {
  int? _hovered;

  @override
  Widget build(BuildContext context) {
    final width = widget.collapsed ? 72.0 : 220.0;
    final colors = context.lumora;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      width: width,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              widget.collapsed ? 12 : 20,
              28,
              12,
              24,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                ),
                if (!widget.collapsed) ...[
                  const SizedBox(width: 12),
                  Text(
                    'Lumora',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
                const Spacer(),
                if (widget.onToggleCollapse != null)
                  IconButton(
                    icon: Icon(
                      widget.collapsed
                          ? Icons.menu_rounded
                          : Icons.menu_open_rounded,
                      size: 20,
                    ),
                    onPressed: widget.onToggleCollapse,
                  ),
              ],
            ),
          ),
          ...List.generate(AnimatedSidebar.items.length, (i) {
            final item = AnimatedSidebar.items[i];
            final selected = widget.selectedIndex == i;
            final hovered = _hovered == i;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: MouseRegion(
                onEnter: (_) => setState(() => _hovered = i),
                onExit: (_) => setState(() => _hovered = null),
                child: Material(
                  color: selected
                      ? AppColors.accent.withValues(alpha: 0.12)
                      : hovered
                          ? colors.surfaceHover
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      widget.onItemSelected(i);
                      context.go(item.route);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.collapsed ? 0 : 14,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: widget.collapsed
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        children: [
                          Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 22,
                            color: selected
                                ? AppColors.accent
                                : colors.textSecondary,
                          ),
                          if (!widget.collapsed) ...[
                            const SizedBox(width: 12),
                            Text(
                              item.label,
                              style: TextStyle(
                                fontWeight:
                                    selected ? FontWeight.w600 : FontWeight.w500,
                                color: selected
                                    ? colors.textPrimary
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
