import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/utils/responsive.dart';
import 'package:lumora/routing/app_routes.dart';
import 'package:lumora/shared/widgets/animated_sidebar.dart';
import 'package:lumora/theme/app_colors.dart';
import 'package:lumora/theme/lumora_colors_extension.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _sidebarCollapsed = false;

  int _indexFromLocation(String location) {
    if (location.startsWith(AppRoutes.search)) return 1;
    if (location.startsWith(AppRoutes.discover)) return 2;
    if (location.startsWith(AppRoutes.bookmarks)) return 3;
    if (location.startsWith(AppRoutes.profile)) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selectedIndex = _indexFromLocation(location);

    if (context.isMobile) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: widget.child,
        bottomNavigationBar: _MobileNav(
          selectedIndex: selectedIndex,
          onSelected: (i) => context.go(AnimatedSidebar.items[i].route),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          AnimatedSidebar(
            selectedIndex: selectedIndex,
            collapsed: _sidebarCollapsed,
            onToggleCollapse: () =>
                setState(() => _sidebarCollapsed = !_sidebarCollapsed),
            onItemSelected: (_) {},
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}

class _MobileNav extends StatelessWidget {
  const _MobileNav({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.lumora;
    final navTheme = Theme.of(context).navigationBarTheme;

    return Container(
      decoration: BoxDecoration(
        color: navTheme.backgroundColor ?? colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onSelected,
          backgroundColor: Colors.transparent,
          elevation: 0,
          height: navTheme.height ?? 64,
          indicatorColor: navTheme.indicatorColor,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: AnimatedSidebar.items
              .map(
                (item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.activeIcon, color: AppColors.accent),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
