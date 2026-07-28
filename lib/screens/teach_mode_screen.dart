import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/buddy_image.dart';
import '../widgets/pill_button.dart';

/// Teach Mode — the child explains a concept out loud and Buddy "listens".
/// Voice capture is simulated for the prototype: tapping the mic toggles a
/// listening state and animates a waveform; once the child has spoken at
/// least once, a "Done teaching" button appears to advance the flow.
class TeachModeScreen extends StatefulWidget {
  const TeachModeScreen({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<TeachModeScreen> createState() => _TeachModeScreenState();
}

class _TeachModeScreenState extends State<TeachModeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  bool _listening = false;
  bool _hasListened = false;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _toggleListening() {
    setState(() {
      _listening = !_listening;
      if (_listening) {
        _hasListened = true;
        _showHint = false;
      }
    });
  }

  void _toggleHint() {
    setState(() => _showHint = !_showHint);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    return ScreenScaffold(
      eyebrow: 'Teach mode',
      title: 'Teach Buddy out loud',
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
                StagePill(text: _listening ? 'Listening…' : 'Ready'),
              ],
            ),
          ),
          SizedBox(width: isTablet ? 28 : 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('EXPLAIN TO BUDDY', style: AppTypography.statLabel()),
                        const SizedBox(height: 8),
                        Text(
                          'How do plants make their food?',
                          style: AppTypography.title(),
                        ),
                        const SizedBox(height: 12),
                        AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, _) => _Waveform(
                            active: _listening,
                            progress: _waveController.value,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: PillButton(
                          label: _listening ? 'Release to finish' : 'Hold to speak',
                          icon: Icons.mic_rounded,
                          onPressed: _toggleListening,
                        ),
                      ),
                      const SizedBox(width: 10),
                      PillButton(
                        label: 'Hint',
                        variant: PillVariant.amberOutline,
                        fullWidth: false,
                        onPressed: _toggleHint,
                      ),
                    ],
                  ),
                  if (_showHint) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.amberBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.amber),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_rounded, color: AppColors.amber, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Tell Buddy: plants use sunlight, water and air to make food.',
                              style: AppTypography.body(color: AppColors.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_hasListened) ...[
                    const SizedBox(height: 16),
                    PillButton(
                      label: 'Done teaching  →',
                      onPressed: widget.onNext,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of small animated bars that pulse like a voice waveform while
/// Buddy is "listening", and sit low and still otherwise.
class _Waveform extends StatelessWidget {
  const _Waveform({required this.active, required this.progress});

  final bool active;
  final double progress;

  static const List<double> _baseHeights = [
    10, 18, 26, 14, 22, 30, 16, 24, 12, 20, 28, 14, 18, 10,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < _baseHeights.length; i++) ...[
            _WaveBar(
              baseHeight: _baseHeights[i],
              index: i,
              active: active,
              progress: progress,
            ),
            if (i != _baseHeights.length - 1) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}

class _WaveBar extends StatelessWidget {
  const _WaveBar({
    required this.baseHeight,
    required this.index,
    required this.active,
    required this.progress,
  });

  final double baseHeight;
  final int index;
  final bool active;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final double factor = active
        ? 0.45 + 0.55 * sin((progress * 2 * pi) + (index * 0.85)).abs()
        : 0.35;
    final double height = (baseHeight * factor).clamp(4.0, 34.0).toDouble();

    return Container(
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: active ? AppColors.progressGreen : AppColors.border,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
