import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_metrics.dart';
import '../theme/app_theme.dart';

/// The M1 screen shell used by every top-level screen: a warm "paper"
/// background with soft peach/green glows, a persistent header row
/// (logo + eyebrow + title on the left, actions + XP star on the right),
/// and the screen body below. Matches the September-2026 screenshot design.
class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.child,
    this.starCount = 12,
    this.actions = const [],
  });

  final String eyebrow;
  final String title;
  final Widget child;
  final int starCount;

  /// Extra header widgets shown to the left of the XP star (e.g. a lesson
  /// progress strip).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;
    final pad = isTablet ? 28.0 : 18.0;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.warmBg, AppColors.warmBg],
        ),
      ),
      child: Stack(
        children: [
          // Soft peach glow, top-left.
          Positioned(
            top: -120,
            left: -80,
            child: _Glow(color: AppColors.warmPeach, size: 360),
          ),
          // Soft green glow, bottom-left.
          Positioned(
            bottom: -140,
            left: -60,
            child: _Glow(color: AppColors.warmGreen, size: 320),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(pad, pad * 0.7, pad, pad * 0.6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  eyebrow: eyebrow,
                  title: title,
                  starCount: starCount,
                  actions: actions,
                  isTablet: isTablet,
                ),
                SizedBox(height: isTablet ? 18 : 12),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.eyebrow,
    required this.title,
    required this.starCount,
    required this.actions,
    required this.isTablet,
  });

  final String eyebrow;
  final String title;
  final int starCount;
  final List<Widget> actions;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const LogoMark(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: AppTypography.eyebrow(color: AppColors.inkMuted)
                    .copyWith(letterSpacing: 0.8),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: AppTypography.headline().copyWith(fontSize: isTablet ? 24 : 20),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        for (final a in actions) ...[a, const SizedBox(width: 10)],
        StarPill(count: starCount),
      ],
    );
  }
}

/// The green rounded-square brand mark with a sparkle — top-left of every
/// screen.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ctaGreen, AppColors.progressGreen],
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppColors.progressGreen.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(Icons.auto_awesome, color: AppColors.greenInk, size: size * 0.5),
    );
  }
}

/// The white "⭐ 12" XP pill in the top-right of every screen.
class StarPill extends StatelessWidget {
  const StarPill({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.amber, size: 20),
          const SizedBox(width: 6),
          Text('$count', style: AppTypography.statNumber().copyWith(fontSize: 16)),
        ],
      ),
    );
  }
}

/// The default white "sticker" card used across the M1 design — rounded,
/// hairline border, and a soft drop shadow that grounds it on the warm bg.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = AppColors.surface,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardEdge.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
