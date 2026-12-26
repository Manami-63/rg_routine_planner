import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rg_routine_planner/app/app.dart';
import 'package:rg_routine_planner/features/privacy/domain/privacy_policy.dart';
import 'package:rg_routine_planner/features/welcome/presentation/welcome_providers.dart';

void main() {
  test('the app and the web page have the same policy', () {
    final page = File('docs/privacy.html').readAsStringSync();
    final body = page.substring(
      page.indexOf('<p class="meta">'),
      page.indexOf('</main>'),
    );
    final parts = [
      for (final match in RegExp(
        r'<(h2|p|li)(?: [^>]*)?>(.*?)</\1>',
        dotAll: true,
      ).allMatches(body))
        (
          switch (match[1]) {
            'h2' => PolicyPart.heading,
            'li' => PolicyPart.bullet,
            _ => PolicyPart.paragraph,
          },
          match[2]!
              .replaceAll(RegExp('<[^>]+>'), '')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim(),
        ),
    ];

    expect(privacyPolicy, parts);
  });

  testWidgets('Home opens the policy, and back returns', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [startWithWelcomeProvider.overrideWithValue(false)],
        child: const RgRoutinePlannerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('What the app collects'), findsOneWidget);
    expect(find.textContaining('rgroutinelab@gmail.com'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('My routines'), findsOneWidget);
  });
}
