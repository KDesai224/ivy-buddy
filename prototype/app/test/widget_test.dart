import 'package:flutter_test/flutter_test.dart';

import 'package:ivybuddy_app/main.dart';

void main() {
  testWidgets('Onboarding screen shows on first launch', (WidgetTester tester) async {
    await tester.pumpWidget(const IvyBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('Tạo IvyBuddy đầu tiên'), findsOneWidget);
    expect(find.text('Bắt đầu huấn luyện'), findsOneWidget);
  });
}
