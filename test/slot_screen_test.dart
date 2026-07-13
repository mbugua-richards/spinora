import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spinora/screens/slot_screen.dart';

void main() {
  testWidgets('SlotScreen renders without throwing runtime exceptions', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SlotScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(SlotScreen), findsOneWidget);
    expect(find.text('TRADE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
