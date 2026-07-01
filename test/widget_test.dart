import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mad/main.dart';

void main() {
  testWidgets('shows the startup screen', (WidgetTester tester) async {
    await tester.pumpWidget(const App());

    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
