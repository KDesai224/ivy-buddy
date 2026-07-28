import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';

/// Parent dashboard — "Maya's progress". Four top-line metric cards plus a
/// weekly study-time chart and an entry point into the detailed learning
/// correction report (PRD: correct/incorrect history + correction loops).
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.onOpenReport});

  final VoidCallback onOpenReport;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    return ScreenScaffold(
      eyebrow: 'For parents',
      title: "Maya's progress",
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // No CrossAxisAlignment.stretch here: this Row sits inside a
            // SingleChildScrollView, so stretching vertically resolves to an
            // infinite constraint and the screen fails to lay out. Each
            // _MetricCard sets its own height instead.
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: Icons.schedule_rounded,
                    label: 'STUDY TIME',
                    value: '42m',
                    sub: 'TODAY',
                    tint: AppColors.mintBg,
                    isTablet: isTablet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.login_rounded,
                    label: 'LOGINS',
                    value: '6',
                    sub: 'THIS WEEK',
                    tint: AppColors.creamBg,
                    isTablet: isTablet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.menu_book_rounded,
                    label: 'LESSONS',
                    value: '3/5',
                    sub: 'REPORTED',
                    tint: AppColors.coralBg,
                    isTablet: isTablet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.emoji_events_rounded,
                    label: 'MISSIONS',
                    value: '7',
                    sub: 'COMPLETED',
                    tint: AppColors.mintBgLight,
                    isTablet: isTablet,
                  ),
                ),
              ],
            ),
            SizedBox(height: isTablet ? 14 : 12),
            SizedBox(
              height: isTablet ? 230 : 190,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _WeeklyChartCard(isTablet: isTablet),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _ReportEntryCard(onTap: onOpenReport),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    required this.tint,
    required this.isTablet,
  });

  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final Color tint;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: isTablet ? 150 : 120,
      child: SoftCard(
        color: tint,
        padding: EdgeInsets.all(isTablet ? 16 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.inkMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.eyebrow(color: AppColors.inkMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: AppTypography.statNumber().copyWith(fontSize: isTablet ? 30 : 24),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(sub, style: AppTypography.statLabel()),
          ],
        ),
      ),
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.isTablet});
  final bool isTablet;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _values = [30.0, 55.0, 40.0, 70.0, 45.0, 20.0, 60.0];

  @override
  Widget build(BuildContext context) {
    final maxValue = _values.reduce((a, b) => a > b ? a : b);
    final minValue = _values.reduce((a, b) => a < b ? a : b);
    // Leaves headroom for the label row + day letters below each bar so the
    // chart never overflows the fixed-height card on a short phone screen.
    final maxBarHeight = isTablet ? 90.0 : 62.0;

    return SoftCard(
      padding: EdgeInsets.all(isTablet ? 18 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('THIS WEEK', style: AppTypography.statLabel()),
          const SizedBox(height: 4),
          Text('Study time by day', style: AppTypography.title()),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < _days.length; i++)
                  _Bar(
                    heightFraction: _values[i] / maxValue,
                    maxBarHeight: maxBarHeight,
                    day: _days[i],
                    isLowest: _values[i] == minValue,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.heightFraction,
    required this.maxBarHeight,
    required this.day,
    required this.isLowest,
  });

  final double heightFraction;
  final double maxBarHeight;
  final String day;
  final bool isLowest;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 14,
          height: (maxBarHeight * heightFraction).clamp(6.0, maxBarHeight),
          decoration: BoxDecoration(
            color: isLowest ? AppColors.mintBg : AppColors.progressGreen,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(day, style: AppTypography.statLabel()),
      ],
    );
  }
}

class _ReportEntryCard extends StatelessWidget {
  const _ReportEntryCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ctaGreen,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // On ctaGreen the readable foreground is ink, not white.
              Text('DETAILED', style: AppTypography.eyebrow(color: AppColors.greenInk)),
              const SizedBox(height: 8),
              Text('Learning correction report',
                  style: AppTypography.title(color: AppColors.ink)),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  'See correct/incorrect history and how many correction loops per session.',
                  style: AppTypography.body(color: AppColors.greenInk),
                  overflow: TextOverflow.fade,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.description_rounded, color: AppColors.ink, size: 20),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, color: AppColors.ink, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
