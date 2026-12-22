import 'package:flutter_test/flutter_test.dart';
import 'package:leasora/main.dart';

void main() {
  testWidgets('Shows the customer sign-in screen', (tester) async {
    await tester.pumpWidget(const LeasoraApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
