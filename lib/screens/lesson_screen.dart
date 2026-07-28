import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/concept_art.dart';
import '../widgets/pill_button.dart';

/// "How plants make food" — the reading screen for Lesson 3 · Plants.
/// A calm two-column layout: the reading passage + concept chips on the
/// left, a "fun fact" callout and the Quick check CTA on the right.
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.onQuickCheck});

  final VoidCallback onQuickCheck;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;
    final gap = isTablet ? 20.0 : 16.0;

    return ScreenScaffold(
      eyebrow: 'Lesson 3 · Plants',
      title: 'How plants make food',
      actions: const [_LessonProgressStrip(step: 0, total: 5)],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: isTablet ? 3 : 2,
            child: SoftCard(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {},
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AppColors.amber,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.volume_up_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'TAP TO HEAR BUDDY READ IT',
                                style: AppTypography.eyebrow(color: AppColors.inkMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Plants are tiny food factories!',
                      style: AppTypography.headline().copyWith(fontSize: isTablet ? 24 : 20),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Plants soak up sunlight with their leaves, drink water "
                      "through their roots, and breathe in air. They mix it all "
                      "up to make their own food. Yum!",
                      style: AppTypography.body(),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: const [
                        Expanded(
                          child: _ConceptChip(
                            concept: 'sunlight',
                            icon: Icons.wb_sunny_rounded,
                            label: 'Sunlight',
                            tint: AppColors.amberBg,
                            iconColor: AppColors.amber,
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _ConceptChip(
                            concept: 'water',
                            icon: Icons.water_drop_rounded,
                            label: 'Water',
                            tint: Color(0x264FA9E8),
                            iconColor: AppColors.skyBlue,
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _ConceptChip(
                            concept: 'air',
                            icon: Icons.air_rounded,
                            label: 'Air',
                            tint: AppColors.mintBg,
                            iconColor: AppColors.primaryGreenDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SoftCard(
                    color: AppColors.coralBg,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('FUN FACT', style: AppTypography.eyebrow(color: AppColors.coral)),
                          const SizedBox(height: 10),
                          Text.rich(
                            TextSpan(
                              style: AppTypography.bodyStrong(),
                              children: [
                                const TextSpan(text: 'This special mix is called '),
                                TextSpan(
                                  text: 'photosynthesis',
                                  style: AppTypography.bodyStrong(color: AppColors.primaryGreenDark),
                                ),
                                const TextSpan(text: '! 🌱'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                PillButton(label: 'Quick check  →', onPressed: onQuickCheck),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The 5-dash lesson-progress strip shown in the header actions row.
class _LessonProgressStrip extends StatelessWidget {
  const _LessonProgressStrip({required this.step, required this.total});

  /// Index (0-based) of the currently-active dash.
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Container(
            width: 18,
            height: 6,
            decoration: BoxDecoration(
              color: i == step ? AppColors.primaryGreen : AppColors.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ],
    );
  }
}

/// A small tinted concept chip — icon over an uppercase label.
class _ConceptChip extends StatelessWidget {
  const _ConceptChip({
    required this.concept,
    required this.icon,
    required this.label,
    required this.tint,
    required this.iconColor,
  });

  /// Content concept key, used to resolve the illustration.
  final String concept;

  /// Drawn only for concepts that have no illustration yet.
  final IconData icon;
  final String label;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConceptImage(
            concept: concept,
            size: 34,
            fallback: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 6),
          Text(
            label.toUpperCase(),
            style: AppTypography.statLabel(),
          ),
        ],
      ),
    );
  }
}
