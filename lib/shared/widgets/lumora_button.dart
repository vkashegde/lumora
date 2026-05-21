import 'package:flutter/material.dart';
import 'package:lumora/theme/app_colors.dart';

enum LumoraButtonVariant { primary, secondary, ghost }

class LumoraButton extends StatefulWidget {
  const LumoraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = LumoraButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final LumoraButtonVariant variant;

  @override
  State<LumoraButton> createState() => _LumoraButtonState();
}

class _LumoraButtonState extends State<LumoraButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;
    BorderSide? border;

    switch (widget.variant) {
      case LumoraButtonVariant.primary:
        bg = AppColors.accent;
        fg = Colors.white;
        border = null;
      case LumoraButtonVariant.secondary:
        bg = isDark ? AppColors.surfaceElevated : AppColors.lightSurfaceElevated;
        fg = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
        border = BorderSide(
          color: isDark ? AppColors.border : AppColors.lightBorder,
        );
      case LumoraButtonVariant.ghost:
        bg = _hovered
            ? (isDark ? AppColors.surfaceHover : AppColors.lightSurfaceElevated)
            : Colors.transparent;
        fg = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
        border = null;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.isLoading ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
            border: border != null ? Border.fromBorderSide(border) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isLoading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: fg,
                  ),
                )
              else ...[
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20, color: fg),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
