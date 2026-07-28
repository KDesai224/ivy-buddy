import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_metrics.dart';
import '../theme/app_theme.dart';

/// The one CTA style used everywhere (DESIGN.md §3.3/§6): full-width pill,
/// 56px tall. Variant controls color, which — per the component table —
/// carries fixed meaning app-wide: green primary, blue "go learn", coral
/// "fix/correct", amber reserved for cosmetic/reward (M2), grey = locked.
enum PillVariant { green, blue, coral, amberOutline, disabled }

/// Stateful so the primary variant can render `ctaGreenPressed` on tap-down —
/// the brand palette specs a pressed green, which a ripple alone wouldn't use.
class PillButton extends StatefulWidget {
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
  State<PillButton> createState() => _PillButtonState();
}

class _PillButtonState extends State<PillButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool isOutline = widget.variant == PillVariant.amberOutline;
    final bool isDisabled = widget.variant == PillVariant.disabled || widget.onPressed == null;

    Color bg;
    Color fg;
    Color? borderColor;

    switch (widget.variant) {
      case PillVariant.green:
        // ctaGreen is a light yellow-green: ink reads at 10.9:1, white at 1.4:1.
        bg = _pressed ? AppColors.ctaGreenPressed : AppColors.ctaGreen;
        fg = AppColors.ink;
        break;
      case PillVariant.blue:
        bg = AppColors.skyBlue;
        fg = AppColors.ink;
        break;
      case PillVariant.coral:
        bg = AppColors.coral;
        fg = AppColors.surface;
        break;
      case PillVariant.amberOutline:
        bg = AppColors.surface;
        fg = AppColors.greenInk;
        borderColor = AppColors.amber;
        break;
      case PillVariant.disabled:
        bg = AppColors.border;
        fg = AppColors.inkMuted;
        break;
    }

    if (isDisabled && widget.variant != PillVariant.disabled) {
      bg = AppColors.border;
      fg = AppColors.inkMuted;
      borderColor = null;
    }

    final child = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: AppTypography.button(color: fg),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return SizedBox(
      width: widget.fullWidth ? double.infinity : null,
      height: AppSpacing.ctaHeight,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: (isOutline && !isDisabled) ? BorderSide(color: borderColor!, width: 1.5) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: isDisabled ? null : widget.onPressed,
          onTapDown: isDisabled ? null : (_) => _setPressed(true),
          onTapUp: isDisabled ? null : (_) => _setPressed(false),
          onTapCancel: isDisabled ? null : () => _setPressed(false),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
