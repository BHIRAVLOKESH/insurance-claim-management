import 'package:flutter_test/flutter_test.dart';
import 'package:insurance_claim_app/main.dart';

void main() {
  testWidgets('Smoke test - App starts and shows Dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const InsuranceApp());
    expect(find.text('Insurance Claims'), findsOneWidget);
  });
}
