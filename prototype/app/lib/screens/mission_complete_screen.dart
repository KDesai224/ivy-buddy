import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/buddy_image.dart';
import '../widgets/pill_button.dart';

/// Celebration screen shown right after the correction loop closes: XP
/// awarded, Buddy levels up, and a closet item unlocks.
class MissionCompleteScreen extends StatelessWidget {
  const MissionCompleteScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    return ScreenScaffold(
      eyebrow: 'Mission complete',
      title: 'Buddy gets it!',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: isTablet ? 300 : 220,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    child: BuddyImage(height: isTablet ? 260 : 180),
                  ),
                ),
                const StagePill(text: 'I got it, Master!'),
              ],
            ),
          ),
          SizedBox(width: isTablet ? 24 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatTile(
                                value: '+120',
                                label: 'XP EARNED',
                                tint: AppColors.mintBg,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatTile(
                                value: 'LV.03',
                                label: 'SPROUT',
                                tint: AppColors.amberBg,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatTile(
                                value: '1',
                                label: 'ITEM UNLOCKED',
                                tint: AppColors.coralBg,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SoftCard(
                          color: AppColors.mintBg,
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: AppColors.mintBgLight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.medical_services_rounded,
                                  color: AppColors.primaryGreen,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('UNLOCKED', style: AppTypography.eyebrow()),
                                    const SizedBox(height: 4),
                                    Text("Doctor's stethoscope", style: AppTypography.bodyStrong()),
                                    Text(
                                      'Added to Buddy’s closet',
                                      style: AppTypography.body().copyWith(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SoftCard(
                          color: AppColors.creamBg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('WHAT’S NEXT', style: AppTypography.eyebrow(color: AppColors.inkMuted)),
                              const SizedBox(height: 6),
                              Text(
                                'Come back tomorrow to teach Buddy about the water cycle.',
                                style: AppTypography.body(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                PillButton(label: 'Continue journey  →', onPressed: onContinue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, required this.tint});

  final String value;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppTypography.statNumber().copyWith(fontSize: 20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.statLabel(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
