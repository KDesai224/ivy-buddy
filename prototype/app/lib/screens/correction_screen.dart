import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/buddy_image.dart';
import '../widgets/pill_button.dart';

/// The error-correction loop (core PRD feature): Buddy deliberately states a
/// wrong fact, the child must pick the correct fix, with up to 3 trials.
/// A correct pick makes Buddy "pronounce" (simulate reading aloud) the right
/// answer and unlocks the CTA to continue. Using up all 3 trials wrong locks
/// the round, reveals the answer, and still lets the child move on.
class CorrectionScreen extends StatefulWidget {
  const CorrectionScreen({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<CorrectionScreen> createState() => _CorrectionScreenState();
}

class _CorrectionScreenState extends State<CorrectionScreen> {
  static const int _correctIndex = 0;
  static const List<String> _options = [
    'Plants make food from sunlight, water and air.',
    'Plants make food from milk and sand.',
    'Plants make food from sugar they buy.',
  ];

  int trial = 1;
  int? wrongIndex;
  bool solved = false;
  bool locked = false;

  void _select(int index) {
    if (solved || locked) return;

    if (index == _correctIndex) {
      setState(() {
        solved = true;
        wrongIndex = null;
      });
      return;
    }

    setState(() {
      wrongIndex = index;
      if (trial >= 3) {
        locked = true;
      } else {
        trial++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    final String stageText = solved ? 'Yay!' : (wrongIndex != null ? 'Oops!' : 'Did I get it?');

    return ScreenScaffold(
      eyebrow: 'Correction · Trial $trial of 3',
      title: "Buddy's turn",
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
                StagePill(text: stageText),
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
                        SoftCard(
                          color: AppColors.coralBg,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('BUDDY SAYS', style: AppTypography.eyebrow(color: AppColors.coral)),
                              const SizedBox(height: 8),
                              Text(
                                '"Plants make their food from milk and sand."',
                                style: AppTypography.bubble(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Fix it for Buddy — pick the correct sentence:', style: AppTypography.bodyStrong()),
                        const SizedBox(height: 10),
                        for (int i = 0; i < _options.length; i++) ...[
                          if (i != 0) const SizedBox(height: 10),
                          _OptionTile(
                            label: String.fromCharCode(65 + i),
                            text: _options[i],
                            state: _tileState(i),
                            onTap: () => _select(i),
                          ),
                        ],
                        if (wrongIndex != null && !locked && !solved) ...[
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_rounded, size: 18, color: AppColors.coral),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Almost — remember the three things from the lesson.',
                                  style: AppTypography.body(color: AppColors.coral),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (locked) ...[
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lock_rounded, size: 18, color: AppColors.coral),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Locked — this gets reported to your parent.',
                                  style: AppTypography.bodyStrong(color: AppColors.coral),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (solved) ...[
                          const SizedBox(height: 14),
                          SoftCard(
                            color: AppColors.mintBg,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('BUDDY PRONOUNCES', style: AppTypography.eyebrow()),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.volume_up_rounded, size: 20, color: AppColors.primaryGreen),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '"Plants make their food from sunlight, water and air!"',
                                        style: AppTypography.bubble(),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                PillButton(
                  label: solved ? 'Nice fix — continue  →' : 'Fix for Buddy',
                  variant: solved ? PillVariant.green : PillVariant.coral,
                  onPressed: (solved || locked) ? widget.onNext : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _TileVisualState _tileState(int index) {
    final bool isCorrect = index == _correctIndex;
    if (solved) {
      return isCorrect ? _TileVisualState.correct : _TileVisualState.dimmed;
    }
    if (locked) {
      return isCorrect ? _TileVisualState.correct : _TileVisualState.dimmed;
    }
    if (wrongIndex == index) {
      return _TileVisualState.wrong;
    }
    return _TileVisualState.neutral;
  }
}

enum _TileVisualState { neutral, wrong, correct, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String label;
  final String text;
  final _TileVisualState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool tappable = state == _TileVisualState.neutral || state == _TileVisualState.wrong;

    Color bg = AppColors.surface;
    Color border = AppColors.border;
    Color textColor = AppColors.ink;
    Color chipBg = AppColors.mintBgLight;
    Color chipText = AppColors.primaryGreenDark;
    Widget? trailing;

    switch (state) {
      case _TileVisualState.neutral:
        break;
      case _TileVisualState.wrong:
        bg = AppColors.coralBg;
        border = AppColors.coral;
        chipBg = AppColors.coral;
        chipText = AppColors.surface;
        trailing = const Icon(Icons.close_rounded, color: AppColors.coral, size: 22);
        break;
      case _TileVisualState.correct:
        bg = AppColors.mintBg;
        border = AppColors.primaryGreen;
        chipBg = AppColors.primaryGreen;
        chipText = AppColors.surface;
        trailing = const Icon(Icons.check_circle_rounded, color: AppColors.primaryGreen, size: 22);
        break;
      case _TileVisualState.dimmed:
        textColor = AppColors.inkMuted;
        break;
    }

    final Widget content = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: state == _TileVisualState.neutral ? 1 : 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(999)),
            child: Text(
              label,
              style: AppTypography.bodyStrong(color: chipText).copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppTypography.body(color: textColor))),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );

    final Widget maybeDimmed = state == _TileVisualState.dimmed
        ? Opacity(opacity: 0.55, child: content)
        : content;

    return InkWell(
      onTap: tappable ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: maybeDimmed,
    );
  }
}
