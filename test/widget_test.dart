import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/main.dart';
import 'package:ledger/services/storage_service.dart';

void main() {
  testWidgets('Ledger app renders', (WidgetTester tester) async {
    final storage = StorageService();
    await storage.init();
    await tester.pumpWidget(LedgerApp(storage: storage));
    expect(find.text('LEDGER'), findsOneWidget);
  });
}
