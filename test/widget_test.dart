import 'package:flutter_test/flutter_test.dart';

import 'package:mad_mini_project/main.dart';

void main() {
  testWidgets('Splash transitions to login home', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmLinkApp());

    expect(find.text('Connecting Farms to Tables'), findsOneWidget);
    expect(find.text('Farm'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('Fresh from Farm to\nYour Door'), findsOneWidget);
  });
}
