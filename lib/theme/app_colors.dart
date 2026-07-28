import 'package:flutter/material.dart';

/// Design tokens — mirrors `DESIGN.md` §3.1 exactly.
/// Color carries meaning consistently across the whole app:
/// green = progress/success/primary action, coral = wrong/needs-fix,
/// amber = hint/almost/reward, blue = "go learn" content action.
///
/// Palette updated 2026-07-28 to the brand set. The single `primaryGreen` is
/// gone, split per spec into two greens with different jobs: [ctaGreen] for
/// buttons and other tappable primary actions, [progressGreen] for progress
/// and success *indicators*. They are not interchangeable.
class AppColors {
  AppColors._();

  // ---- Brand palette (DESIGN.md §3.1) ----
  static const progressGreen = Color(0xFF86C41E);
  static const ctaGreen = Color(0xFFBFEC6A);
  static const ctaGreenPressed = Color(0xFFA5DE3D);
  static const mintBg = Color(0xFFB2D5B8);
  static const coral = Color(0xFFED3524);
  static const amber = Color(0xFFF3C348);
  static const amberBg = Color(0xFFFBF0D6);
  static const skyBlue = Color(0xFF4FB7E4);
  static const skyBg = Color(0xFFE7F8FF);
  static const creamBg = Color(0xFFFEF8E0);
  static const ink = Color(0xFF1F2A24);
  static const inkMuted = Color(0xFF6B7873);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE7EDE9);
  static const darkPanel = Color(0xFF16241B);

  // ---- Derived tints (NOT brand tokens — replace when a designer specs them) ----
  // The spec drops `primaryGreenDark`, `coralBg` and `mintBgLight` but the UI
  // still needs those three roles, so they are derived from the brand colors
  // using the recipe DESIGN.md §3.1 suggests ("a ~12% tint of coral"). Each is
  // contrast-checked against the surfaces it actually lands on.

  /// Readable green for *text and icons*. The brand greens are far too light
  /// to write with: `progressGreen` on white is only 2.1:1 and `ctaGreen` is
  /// 1.4:1. This is `progressGreen` darkened 60% toward black — 8.1:1 on
  /// white, 5.1:1 on `mintBg`, so it clears WCAG AA on every surface we use.
  static const greenInk = Color(0xFF3C580E);

  /// Coral for *text* (hint lines, error captions). Brand `coral` is 3.5:1 on
  /// the warm background — under AA for 15px body copy. Darkened 18%: 4.9:1.
  /// Fills, borders and icons keep the brand [coral].
  static const coralInk = Color(0xFFC22B1E);

  /// ~12% tint of [coral] — the wrong/needs-fixing surface wash.
  static const coralBg = Color(0xFFFDE7E5);

  /// Soft mint wash. `mintBg` is now a mid-tone (it carries ink text at
  /// 9.3:1); this lighter step is for badges and stat tiles that sit *on* a
  /// white card and would otherwise read as heavy blocks.
  static const mintBgLight = Color(0xFFE4F0E6);

  /// Picks whichever of [ink] / [surface] contrasts better against [background].
  ///
  /// The brand palette mixes light fills (`ctaGreen`, `amber`) with dark ones
  /// (`coral`), so "white text on the accent color" is no longer a safe blanket
  /// rule — it lands at 1.4:1 on `ctaGreen`. Use this anywhere the fill color
  /// is chosen at runtime (voice chips, tinted tiles).
  static Color readableOn(Color background) {
    // WCAG relative luminance; the 0.05 terms are the standard offsets.
    final double bg = background.computeLuminance();
    final double withInk = (bg + 0.05) / (ink.computeLuminance() + 0.05);
    final double withSurface = (surface.computeLuminance() + 0.05) / (bg + 0.05);
    return withInk >= withSurface ? ink : surface;
  }

  // Warm "paper" background system for the M1 screenshot design — a cream
  // base with a soft peach glow (top-left) and green glow (bottom-left) so
  // the screen reads warm and toy-like rather than clinical white.
  static const warmBg = Color(0xFFF3ECDD);
  static const warmPeach = Color(0xFFF6E1CE);
  static const warmGreen = Color(0xFFE6F0DC);
  // Soft "sticker card" edge — a faint dark line under each card.
  static const cardEdge = Color(0xFF243026);
}
