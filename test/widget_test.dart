import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dapurkos/main.dart';

void main() {
  testWidgets('DapurKos app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurKosApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}