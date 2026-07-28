import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/buddy_image.dart';
import '../widgets/pill_button.dart';

/// Quick Check — a Cambridge-YLE-style multiple-choice question the child
/// must answer correctly before moving on to teach Buddy. Proves the child
/// actually understood the plants lesson (photosynthesis basics) rather
/// than just clicking through.
class QuickCheckScreen extends StatefulWidget {
  const QuickCheckScreen({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<QuickCheckScreen> createState() => _QuickCheckScreenState();
}

class _QuickCheckScreenState extends State<QuickCheckScreen> {
  static const List<String> _options = [
    'Sunlight, water and air',
    'Milk and cookies',
    'Sand and rocks',
    'Only water',
  ];
  static const List<String> _letters = ['A', 'B', 'C', 'D'];
  static const int _correctIndex = 0;

  int? _selectedIndex;

  bool get _solved => _selectedIndex == _correctIndex;

  void _select(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;
    final bool showHint = _selectedIndex != null && _selectedIndex != _correctIndex;

    return ScreenScaffold(
      eyebrow: 'Quick check · Plants',
      title: 'Pick the right answer',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: isTablet ? 300 : 220,
            child: Column(
              children: [
                Expanded(
                  child: Align(
                    child: BuddyImage(height: isTablet ? 260 : 180),
                  ),
                ),
                const StagePill(text: 'Thinking…'),
              ],
            ),
          ),
          SizedBox(width: isTablet ? 28 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('QUESTION', style: AppTypography.statLabel()),
                      const SizedBox(height: 8),
                      Text(
                        'What do plants use to make their own food?',
                        style: AppTypography.title(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int i = 0; i < _options.length; i++) ...[
                          _OptionTile(
                            letter: _letters[i],
                            text: _options[i],
                            status: _selectedIndex != i
                                ? _TileStatus.normal
                                : (i == _correctIndex ? _TileStatus.correct : _TileStatus.wrong),
                            onTap: () => _select(i),
                          ),
                          if (i != _options.length - 1) const SizedBox(height: 12),
                        ],
                        if (showHint) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Not quite — think about what a plant drinks and soaks up.',
                            style: AppTypography.bodyStrong(color: AppColors.coralInk),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                PillButton(
                  label: 'Great — now teach Buddy  →',
                  onPressed: _solved ? widget.onNext : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _TileStatus { normal, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.status,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _TileStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color border;
    late final Color badgeBg;
    late final Color badgeFg;
    Widget? trailing;

    switch (status) {
      case _TileStatus.normal:
        bg = AppColors.surface;
        border = AppColors.border;
        badgeBg = AppColors.mintBgLight;
        badgeFg = AppColors.ink;
        break;
      case _TileStatus.correct:
        bg = AppColors.mintBg;
        border = AppColors.progressGreen;
        badgeBg = AppColors.progressGreen;
        badgeFg = AppColors.ink;
        trailing = const Icon(Icons.check_circle_rounded, color: AppColors.progressGreen, size: 26);
        break;
      case _TileStatus.wrong:
        bg = AppColors.coralBg;
        border = AppColors.coral;
        badgeBg = AppColors.coral;
        badgeFg = AppColors.surface;
        trailing = const Icon(Icons.cancel_rounded, color: AppColors.coral, size: 26);
        break;
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
                child: Text(letter, style: AppTypography.bodyStrong(color: badgeFg)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: AppTypography.bodyStrong())),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
