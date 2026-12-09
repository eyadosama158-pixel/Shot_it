import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shot_it/main.dart';

void main() {
  testWidgets('ShotItApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ShotItApp(initialThemeMode: ThemeMode.system),
    );
    expect(find.byType(ShotItApp), findsOneWidget);
  });
}
