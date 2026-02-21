// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';

import 'package:carpooling_frontend/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CarpoolingApp());
    expect(find.byType(CarpoolingApp), findsOneWidget);
  });
}
