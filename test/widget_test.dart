import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supply_chain_app/main.dart';

void main() {
  testWidgets('App starts without errors', (WidgetTester tester) async {
    // Verify the app builds successfully
    await tester.pumpWidget(const SmartWarehouseApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
