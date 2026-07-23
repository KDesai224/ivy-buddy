import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/buddy_image.dart';
import '../widgets/pill_button.dart';

/// The Settings tab — doubles as the "Create your Buddy" customization
/// screen: rename Buddy, pick a voice + shape, and toggle basic app
/// preferences.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController(text: 'Buddy');
  String _name = 'Buddy';

  int _voiceIndex = 0;
  int _shapeIndex = 0;

  bool _soundEffects = true;
  bool _backgroundMusic = false;
  bool _parentLock = true;

  static const List<_VoiceOption> _voices = [
    _VoiceOption('Sunny', AppColors.amber),
    _VoiceOption('Coral', AppColors.coral),
    _VoiceOption('Sky', AppColors.skyBlue),
  ];

  static const List<String> _shapes = ['Round', 'Square', 'Star'];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 900;

    return ScreenScaffold(
      eyebrow: 'Settings',
      title: 'Your Buddy',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: isTablet ? 320 : 230,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.center,
                    child: BuddyImage(height: isTablet ? 280 : 190),
                  ),
                ),
                StagePill(text: _name.isEmpty ? 'Buddy' : _name),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('BUDDY NAME', style: AppTypography.statLabel()),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          style: AppTypography.title(),
                          cursorColor: AppColors.primaryGreen,
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (v) => setState(() => _name = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('BUDDY VOICE', style: AppTypography.statLabel()),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (int i = 0; i < _voices.length; i++) ...[
                              if (i != 0) const SizedBox(width: 10),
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
                            for (int i = 0; i < _shapes.length; i++) ...[
                              if (i != 0) const SizedBox(width: 10),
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
                  const SizedBox(height: 12),
                  SoftCard(
                    child: Column(
                      children: [
                        _ToggleRow(
                          icon: Icons.volume_up_rounded,
                          label: 'Sound effects',
                          value: _soundEffects,
                          onChanged: (v) => setState(() => _soundEffects = v),
                        ),
                        Divider(color: AppColors.border),
                        _ToggleRow(
                          icon: Icons.music_note_rounded,
                          label: 'Background music',
                          value: _backgroundMusic,
                          onChanged: (v) => setState(() => _backgroundMusic = v),
                        ),
                        Divider(color: AppColors.border),
                        _ToggleRow(
                          icon: Icons.lock_rounded,
                          label: 'Parent lock',
                          value: _parentLock,
                          onChanged: (v) => setState(() => _parentLock = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PillButton(
                    label: 'Save changes',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saved!')),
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

class _VoiceOption {
  const _VoiceOption(this.label, this.color);

  final String label;
  final Color color;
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
    final fg = selected ? AppColors.surface : color;
    return Material(
      color: selected ? color : color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_circle_fill_rounded, color: fg, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.bodyStrong(color: fg),
                  overflow: TextOverflow.ellipsis,
                ),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.primaryGreen : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.bodyStrong(
              color: selected ? AppColors.primaryGreenDark : AppColors.ink,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.inkMuted, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTypography.bodyStrong())),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primaryGreen,
          ),
        ],
      ),
    );
  }
}
