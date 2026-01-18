import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:sanjeevani/main.dart';

void main() {
  testWidgets('Add to cart then remove item from cart', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Navigate to diagnostic centers
    final centersFinder = find.text('Find Diagnostic Centers');
    expect(centersFinder, findsOneWidget);
    await tester.tap(centersFinder);
    await tester.pumpAndSettle();

    // Open center and add test to cart
    final centerTile = find.text('City Diagnostics');
    expect(centerTile, findsOneWidget);
    await tester.tap(centerTile);
    await tester.pumpAndSettle();

    final addButton = find.widgetWithText(ElevatedButton, 'Add');
    expect(addButton, findsOneWidget);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    // Open cart
    final cartIcon = find.byIcon(Icons.shopping_cart);
    expect(cartIcon, findsOneWidget);
    await tester.tap(cartIcon);
    await tester.pumpAndSettle();

    // Ensure cart shows item
    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('CBC'), findsOneWidget);

    // Remove item
    final removeBtn = find.byKey(const Key('cart-remove-0'));
    expect(removeBtn, findsOneWidget);
    await tester.tap(removeBtn);
    await tester.pumpAndSettle();

    // Cart should be empty: tapping cart icon should not open the sheet
    await tester.tap(cartIcon);
    await tester.pumpAndSettle();
    expect(find.text('Your Cart'), findsNothing);
  });
}
