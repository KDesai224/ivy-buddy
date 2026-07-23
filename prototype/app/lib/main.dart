import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'root_shell.dart';
import 'state/app_state.dart';
import 'state/app_state_scope.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Landscape-only per design.md §7.1 — PM direction, phone + tablet.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const IvyBuddyApp());
}

class IvyBuddyApp extends StatefulWidget {
  const IvyBuddyApp({super.key});

  @override
  State<IvyBuddyApp> createState() => _IvyBuddyAppState();
}

class _IvyBuddyAppState extends State<IvyBuddyApp> {
  final AppState _appState = AppState();

  @override
  void initState() {
    super.initState();
    // Preview/demo hook: `?seed=home` skips onboarding so a specific screen
    // can be opened directly (e.g. for design review). Harmless no-op
    // otherwise. Remove before ship.
    if (Uri.base.queryParameters['seed'] == 'home') {
      _appState.completeOnboarding(name: 'Buddy', voice: 'Sunny');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'IvyBuddy',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const RootShell(),
      ),
    );
  }
}
