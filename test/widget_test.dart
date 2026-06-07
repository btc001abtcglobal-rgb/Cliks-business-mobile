import 'package:flutter_test/flutter_test.dart';
import 'package:btc_business/app.dart';

void main() {
  testWidgets('App navigation smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the Dashboard screen title is shown.
    expect(find.text('CLIKS Business'), findsOneWidget);
    
    // Verify that the bottom navigation bar items are present.
    expect(find.text('Books'), findsOneWidget);
    expect(find.text('Payments'), findsOneWidget);
    expect(find.text('Social'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Tap on Payments tab and trigger a frame.
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();

    // Verify that we navigated to Payments Hub
    expect(find.text('Payments Hub'), findsOneWidget);
  });
}
