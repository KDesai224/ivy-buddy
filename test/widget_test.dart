import 'package:flutter_test/flutter_test.dart';

import 'package:ivy_buddy/main.dart';

void main() {
  testWidgets('Onboarding screen shows on first launch', (WidgetTester tester) async {
    await tester.pumpWidget(const IvyBuddyApp());
    await tester.pumpAndSettle();

    expect(find.text('Create your Buddy'), findsOneWidget);
    expect(find.text('NAME YOUR BUDDY'), findsOneWidget);
    expect(find.text('Meet Buddy  →'), findsOneWidget);
  });
}
