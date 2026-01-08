import 'package:flutter_test/flutter_test.dart';

import 'package:fraudguard/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FraudGuardApp());

    // Verify that the app title is present.
    expect(find.text('FraudGuard'), findsOneWidget);
  });
}
