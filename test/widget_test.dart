import 'package:flutter_test/flutter_test.dart';

import 'package:tech_shop/app.dart';

void main() {
  testWidgets('SetupRequiredApp shows Firebase setup instructions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SetupRequiredApp());

    expect(find.text('Configuration Firebase requise'), findsOneWidget);
  });
}
