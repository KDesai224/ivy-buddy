import 'package:flutter/material.dart';

import 'screens/correction_report_screen.dart';
import 'screens/correction_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/mind_map_screen.dart';
import 'screens/mission_complete_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/quick_check_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/teach_mode_screen.dart';
import 'state/app_state_scope.dart';
import 'widgets/bottom_tab_bar.dart';

/// The steps of the core M1 teach-back loop, all living inside the LESSONS
/// tab: read the lesson → quick MCQ check → build the mind map → teach Buddy
/// out loud → correct Buddy's mistake → mission complete. This is the "heart
/// of the product" loop from the PRD (view → teach → correct → earn XP).
enum LessonStage { lesson, quickCheck, mindMap, teach, correction, complete }

/// Root navigation shell — 4 persistent tabs (HOME / LESSONS / PROGRESS /
/// SETTINGS). Onboarding gates everything on first run. The LESSONS tab
/// internally sequences the teach-back loop; the PROGRESS tab toggles into
/// the correction report detail.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  AppTab _tab = AppTab.home;
  LessonStage _stage = LessonStage.lesson;
  bool _showReport = false;

  void _setStage(LessonStage stage) => setState(() => _stage = stage);

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    if (!state.isOnboarded) {
      return const Scaffold(body: SafeArea(child: OnboardingScreen()));
    }

    final Widget body;
    switch (_tab) {
      case AppTab.home:
        body = HomeScreen(
          onTeachNow: () => setState(() {
            _tab = AppTab.missions;
            _stage = LessonStage.lesson;
          }),
        );
        break;
      case AppTab.missions:
        body = _buildLessonFlow();
        break;
      case AppTab.report:
        body = _showReport
            ? CorrectionReportScreen(onBack: () => setState(() => _showReport = false))
            : ProgressScreen(onOpenReport: () => setState(() => _showReport = true));
        break;
      case AppTab.buddy:
        body = const SettingsScreen();
        break;
    }

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(key: ValueKey('$_tab-$_stage-$_showReport'), child: body),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: BottomTabBar(
          current: _tab,
          onSelect: (tab) => setState(() {
            _tab = tab;
            _showReport = false;
          }),
        ),
      ),
    );
  }

  Widget _buildLessonFlow() {
    switch (_stage) {
      case LessonStage.lesson:
        return LessonScreen(onQuickCheck: () => _setStage(LessonStage.quickCheck));
      case LessonStage.quickCheck:
        return QuickCheckScreen(onNext: () => _setStage(LessonStage.mindMap));
      case LessonStage.mindMap:
        return MindMapScreen(onNext: () => _setStage(LessonStage.teach));
      case LessonStage.teach:
        return TeachModeScreen(onNext: () => _setStage(LessonStage.correction));
      case LessonStage.correction:
        return CorrectionScreen(onNext: () => _setStage(LessonStage.complete));
      case LessonStage.complete:
        return MissionCompleteScreen(
          onContinue: () => setState(() {
            _stage = LessonStage.lesson;
            _tab = AppTab.home;
          }),
        );
    }
  }
}
