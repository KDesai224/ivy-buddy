import 'package:flutter/material.dart';

import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/buddy_image.dart';
import '../widgets/pill_button.dart';

/// 5.1 Create your Buddy — first-run onboarding (R01 Shape & Design, voice
/// selection). No skip: naming Buddy is the emotional hook the whole
/// retention model depends on, so it's mandatory before anything else.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController =
      TextEditingController(text: 'Buddy');

  static const _voices = [
    (label: 'Sunny', color: AppColors.amber),
    (label: 'Coral', color: AppColors.coral),
    (label: 'Sky', color: AppColors.skyBlue),
  ];
  static const _shapes = ['Round', 'Square', 'Star'];

  int _voiceIndex = 0;
  int _shapeIndex = 0;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    return ScreenScaffold(
      eyebrow: 'Onboarding',
      title: 'Create your Buddy',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left rail: Buddy hero.
          SizedBox(
            width: isTablet ? 320 : 230,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    child: BuddyImage(height: isTablet ? 300 : 200),
                  ),
                ),
                const StagePill(text: 'Buddy'),
              ],
            ),
          ),
          SizedBox(width: isTablet ? 28 : 18),
          // Right pane: name + voice + shape + CTA.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('NAME YOUR BUDDY', style: AppTypography.statLabel()),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          style: AppTypography.title(),
                          cursorColor: AppColors.greenInk,
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Buddy',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PICK A VOICE', style: AppTypography.statLabel()),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (var i = 0; i < _voices.length; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Expanded(
                                child: _VoiceChip(
                                  label: _voices[i].label,
                                  color: _voices[i].color,
                                  selected: _voiceIndex == i,
                                  onTap: () => setState(() => _voiceIndex = i),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("BUDDY'S SHAPE", style: AppTypography.statLabel()),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (var i = 0; i < _shapes.length; i++) ...[
                              if (i > 0) const SizedBox(width: 10),
                              Expanded(
                                child: _ShapeChip(
                                  label: _shapes[i],
                                  selected: _shapeIndex == i,
                                  onTap: () => setState(() => _shapeIndex = i),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PillButton(
                    label: 'Meet Buddy  →',
                    onPressed: () {
                      final name = _nameController.text.trim();
                      state.completeOnboarding(
                        name: name.isEmpty ? 'Buddy' : name,
                        voice: _voices[_voiceIndex].label,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceChip extends StatelessWidget {
  const _VoiceChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.play_circle_fill_rounded,
                  size: 20, color: selected ? AppColors.readableOn(color) : color),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTypography.button(
                    color: selected ? AppColors.readableOn(color) : AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShapeChip extends StatelessWidget {
  const _ShapeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.mintBg : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.progressGreen : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTypography.button(
                color: selected ? AppColors.greenInk : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
