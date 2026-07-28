import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum AppTab { home, missions, buddy, report }

/// Global bottom tab bar (design.md §3.3/§4, landscape variant §7.4).
/// PM direction was to keep the bar at the bottom rather than move to a
/// side rail — in landscape it's just shorter, with icon+label side by
/// side per tab instead of stacked, since vertical space is scarce here.
class BottomTabBar extends StatelessWidget {
  const BottomTabBar({super.key, required this.current, required this.onSelect});

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  static const _tabs = [
    (tab: AppTab.home, icon: Icons.home_rounded, label: 'HOME'),
    (tab: AppTab.missions, icon: Icons.menu_book_rounded, label: 'LESSONS'),
    (tab: AppTab.report, icon: Icons.bar_chart_rounded, label: 'PROGRESS'),
    (tab: AppTab.buddy, icon: Icons.settings_rounded, label: 'SETTINGS'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          for (final entry in _tabs)
            Expanded(
              child: _TabButton(
                icon: entry.icon,
                label: entry.label,
                active: current == entry.tab,
                onTap: () => onSelect(entry.tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.icon, required this.label, required this.active, required this.onTap});

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Active pill is ctaGreen, which needs ink rather than white on top.
    final color = active ? AppColors.ink : AppColors.inkMuted;
    return InkWell(
      onTap: onTap,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.ctaGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(label,
                  style: AppTypography.bodyStrong(color: color)
                      .copyWith(fontSize: 12, letterSpacing: 0.4)),
            ],
          ),
        ),
      ),
    );
  }
}
