// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:sanjeevani/main.dart';

void main() {
  testWidgets('Home screen displays title and buttons', (WidgetTester tester) async {
    // Build app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify title and key buttons exist
    expect(find.text('Sanjeevani'), findsOneWidget);
    expect(find.text('Find Blood Banks'), findsOneWidget);
    expect(find.text('Find Diagnostic Centers'), findsOneWidget);
  });
}
