import 'package:flutter_test/flutter_test.dart';
import 'package:jastipie/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that splash screen shows up
    expect(find.text('Jastip App'), findsOneWidget);
  });
}