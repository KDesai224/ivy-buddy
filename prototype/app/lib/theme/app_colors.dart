import 'package:flutter/material.dart';

/// Design tokens — mirrors `design.md` §3.1 exactly.
/// Color carries meaning consistently across the whole app:
/// green = progress/success/primary action, coral = wrong/needs-fix,
/// amber = hint/almost/reward, blue = "go learn" content action.
class AppColors {
  AppColors._();

  static const primaryGreen = Color(0xFF3FA75C);
  static const primaryGreenDark = Color(0xFF2C8548);
  static const mintBg = Color(0xFFDCEFE0);
  static const mintBgLight = Color(0xFFEFF8F1);
  static const creamBg = Color(0xFFFBF4E9);
  static const skyBlue = Color(0xFF4FA9E8);
  static const coral = Color(0xFFF0665B);
  static const coralBg = Color(0xFFFCE7E5);
  static const amber = Color(0xFFF3C348);
  static const amberBg = Color(0xFFFBF0D6);
  static const ink = Color(0xFF1F2A24);
  static const inkMuted = Color(0xFF6B7873);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE7EDE9);
  static const darkPanel = Color(0xFF16241B);

  // Warm "paper" background system for the M1 screenshot design — a cream
  // base with a soft peach glow (top-left) and green glow (bottom-left) so
  // the screen reads warm and toy-like rather than clinical white.
  static const warmBg = Color(0xFFF3ECDD);
  static const warmPeach = Color(0xFFF6E1CE);
  static const warmGreen = Color(0xFFE6F0DC);
  // Soft "sticker card" edge — a faint dark line under each card.
  static const cardEdge = Color(0xFF243026);
}
