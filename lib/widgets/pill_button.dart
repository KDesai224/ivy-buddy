import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_metrics.dart';
import '../theme/app_theme.dart';

/// The one CTA style used everywhere (design.md §3.3/§6): full-width pill,
/// 56px tall. Variant controls color, which — per the component table —
/// carries fixed meaning app-wide: green primary, blue "go learn", coral
/// "fix/correct", amber reserved for cosmetic/reward (M2), grey = locked.
enum PillVariant { green, blue, coral, amberOutline, disabled }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PillVariant.green,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillVariant variant;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final bool isOutline = variant == PillVariant.amberOutline;
    final bool isDisabled = variant == PillVariant.disabled || onPressed == null;

    Color bg;
    Color fg;
    Color? borderColor;

    switch (variant) {
      case PillVariant.green:
        bg = AppColors.primaryGreen;
        fg = AppColors.surface;
        break;
      case PillVariant.blue:
        bg = AppColors.skyBlue;
        fg = AppColors.surface;
        break;
      case PillVariant.coral:
        bg = AppColors.coral;
        fg = AppColors.surface;
        break;
      case PillVariant.amberOutline:
        bg = AppColors.surface;
        fg = AppColors.primaryGreenDark;
        borderColor = AppColors.amber;
        break;
      case PillVariant.disabled:
        bg = AppColors.border;
        fg = AppColors.inkMuted;
        break;
    }

    if (isDisabled && variant != PillVariant.disabled) {
      bg = AppColors.border;
      fg = AppColors.inkMuted;
      borderColor = null;
    }

    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            style: AppTypography.button(color: fg),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: AppSpacing.ctaHeight,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: (isOutline && !isDisabled) ? BorderSide(color: borderColor!, width: 1.5) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: isDisabled ? null : onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
