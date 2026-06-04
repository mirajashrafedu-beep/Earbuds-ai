import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:translation_earbuds/app.dart';

void main() {
  testWidgets('App loads splash route', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: TranslationEarbudsApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
