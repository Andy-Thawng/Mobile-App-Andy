import 'package:assignment_pjt/features/inventory/presentation/screens/supplier_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SupplierFormScreen shows validation when name is empty',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SupplierFormScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap the main button (for new supplier it's "Create Supplier")
    await tester.tap(find.text('Create Supplier'));
    await tester.pump(); // show SnackBar

    // Expect validation message
    expect(find.text('Please enter supplier name.'), findsOneWidget);
  });
}