import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/buddy_image.dart';

/// 5.2 Home — "Today's Mission". Buddy's identity + evolution stage on the
/// left, the level/XP card and today's lesson entry point on the right.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onTeachNow});

  /// Enters today's lesson flow (Lessons tab).
  final VoidCallback onTeachNow;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    return ScreenScaffold(
      eyebrow: 'Good afternoon, Maya',
      title: "Today's Mission",
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left rail: evolution stage pill + Buddy hero.
          SizedBox(
            width: isTablet ? 320 : 230,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const StagePill(text: 'Stage 2 · Cracked Shell'),
                SizedBox(height: isTablet ? 6 : 4),
                Expanded(
                  child: Align(
                    alignment: Alignment.center,
                    child: BuddyImage(height: isTablet ? 300 : 210),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: isTablet ? 28 : 18),
          // Right pane: level card + today's lesson.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LevelCard(isTablet: isTablet),
                  SizedBox(height: isTablet ? 16 : 12),
                  _LessonCard(onTap: onTeachNow, isTablet: isTablet),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.isTablet});
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: EdgeInsets.all(isTablet ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('LEVEL 2 · SPROUT', style: AppTypography.eyebrow()),
                    const SizedBox(height: 4),
                    Text('XP to next stage', style: AppTypography.title()),
                  ],
                ),
              ),
              Text('120 / 200',
                  style: AppTypography.bodyStrong(color: AppColors.inkMuted)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 120 / 200,
              minHeight: 10,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(AppColors.progressGreen),
            ),
          ),
          SizedBox(height: isTablet ? 16 : 12),
          Row(
            children: const [
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColors.coral,
                  tint: AppColors.coralBg,
                  value: '4',
                  label: 'STREAK',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.emoji_events_rounded,
                  iconColor: AppColors.greenInk,
                  tint: AppColors.mintBg,
                  value: '7',
                  label: 'MISSIONS',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.bolt_rounded,
                  iconColor: AppColors.greenInk,
                  tint: AppColors.mintBg,
                  value: '120',
                  label: 'XP',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.tint,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final Color tint;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          Text(value, style: AppTypography.statNumber().copyWith(fontSize: 20)),
          const SizedBox(height: 2),
          Text(label, style: AppTypography.statLabel()),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.onTap, required this.isTablet});
  final VoidCallback onTap;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ctaGreen,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(isTablet ? 22 : 18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // On ctaGreen the readable foreground is ink, not white.
                    Text('LESSON 3 · PLANTS',
                        style: AppTypography.eyebrow(color: AppColors.greenInk)),
                    const SizedBox(height: 6),
                    Text('How plants make their food',
                        style: AppTypography.title(color: AppColors.ink)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: AppColors.greenInk, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
