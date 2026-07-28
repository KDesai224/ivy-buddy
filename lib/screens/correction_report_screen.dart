import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/pill_button.dart';

/// Detail view of the learning correction log — correct/incorrect history
/// and how many correction loops happened per session (PRD requirement).
class CorrectionReportScreen extends StatelessWidget {
  const CorrectionReportScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  static const _sessions = [
    _Session(topic: 'Plants · Photosynthesis', date: 'Today', loops: 1, passed: true),
    _Session(topic: 'English · Present tense', date: 'Yesterday', loops: 0, passed: true),
    _Session(topic: 'Numbers · Sequences', date: '2 days ago', loops: 2, passed: true),
  ];

  @override
  Widget build(BuildContext context) {
    return ScreenScaffold(
      eyebrow: 'For parents',
      title: 'Learning correction report',
      actions: [
        InkWell(
          onTap: onBack,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: AppColors.ink, size: 20),
          ),
        ),
      ],
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                Expanded(
                  child: _StatTile(value: '86%', label: 'ACCURACY', tint: AppColors.mintBg),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                      value: '1.0', label: 'AVG LOOPS/SESSION', tint: AppColors.creamBg),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                      value: '3/3', label: 'SESSIONS PASSED', tint: AppColors.mintBgLight),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('RECENT SESSIONS', style: AppTypography.statLabel()),
            const SizedBox(height: 8),
            for (var i = 0; i < _sessions.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _SessionRow(session: _sessions[i]),
            ],
            const SizedBox(height: 16),
            PillButton(
              label: '←  Back to progress',
              variant: PillVariant.amberOutline,
              onPressed: onBack,
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(value, style: AppTypography.statNumber().copyWith(fontSize: 22)),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.statLabel(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Session {
  const _Session({
    required this.topic,
    required this.date,
    required this.loops,
    required this.passed,
  });

  final String topic;
  final String date;
  final int loops;
  final bool passed;
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});
  final _Session session;

  @override
  Widget build(BuildContext context) {
    Color loopTint;
    Color loopColor;
    if (session.loops == 0) {
      loopTint = AppColors.mintBg;
      loopColor = AppColors.primaryGreenDark;
    } else if (session.loops == 1) {
      loopTint = AppColors.amberBg;
      loopColor = AppColors.amber;
    } else {
      loopTint = AppColors.coralBg;
      loopColor = AppColors.coral;
    }

    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(session.topic, style: AppTypography.bodyStrong()),
                const SizedBox(height: 2),
                Text(session.date, style: AppTypography.body().copyWith(fontSize: 13)),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: loopTint,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${session.loops} correction loop${session.loops == 1 ? '' : 's'}',
                  style: AppTypography.statLabel(color: loopColor),
                ),
              ),
              const SizedBox(width: 12),
              if (session.passed) ...[
                const Icon(Icons.check_circle_rounded, color: AppColors.primaryGreen, size: 18),
                const SizedBox(width: 4),
                Text('Passed', style: AppTypography.bodyStrong(color: AppColors.primaryGreen)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
