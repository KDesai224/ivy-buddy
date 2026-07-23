import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The Buddy hero — the supplied 3D "IvyBuddy" render (sprout-headed robot),
/// per the design asset the PM provided. Replaces the old vector avatar as
/// the character's on-screen identity. Sits on a soft radial halo with a
/// grounding shadow so it reads as a toy standing on the surface, not a
/// pasted cut-out.
class BuddyImage extends StatelessWidget {
  const BuddyImage({super.key, this.height = 300, this.halo = true});

  final double height;
  final bool halo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (halo)
            Container(
              width: height * 0.9,
              height: height * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.warmGreen.withValues(alpha: 0.9),
                    AppColors.warmGreen.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          // Grounding shadow ellipse under Buddy's feet.
          Positioned(
            bottom: height * 0.06,
            child: Container(
              width: height * 0.42,
              height: height * 0.07,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Image.asset(
            'assets/images/ivy_buddy.png',
            height: height,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ],
      ),
    );
  }
}

/// The white "STAGE 2 · CRACKED SHELL" evolution pill shown near Buddy.
class StagePill extends StatelessWidget {
  const StagePill({super.key, required this.text});

  final String text;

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
      child: Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          height: 1.2,
          color: AppColors.primaryGreenDark,
        ),
      ),
    );
  }
}
