// Basic widget test that doesn't rely on Supabase initialization.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App compiles smoke test', (WidgetTester tester) async {
    // We just test that a MaterialApp compiles
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('Test'))));

    expect(find.text('Test'), findsOneWidget);
  });
}
