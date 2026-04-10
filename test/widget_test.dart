import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foodx_app/main.dart';

void main() {
  testWidgets('FoodX App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp()); // ✅ FIXED

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}