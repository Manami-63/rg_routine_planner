import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rg_routine_planner/app/app.dart';
import 'package:rg_routine_planner/features/feedback/presentation/send_feedback.dart';
import 'package:rg_routine_planner/features/welcome/presentation/welcome_providers.dart';

void main() {
  late List<Uri> opened;

  Future<void> pumpHome(WidgetTester tester, {required bool canOpen}) async {
    opened = [];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          startWithWelcomeProvider.overrideWithValue(false),
          appVersionProvider.overrideWith((ref) async => '1.2.3 (4)'),
          systemDescriptionProvider.overrideWithValue('Test OS 1'),
          emailLauncherProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return canOpen;
          }),
        ],
        child: const RgRoutinePlannerApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Send feedback opens an email with the version', (tester) async {
    await pumpHome(tester, canOpen: true);

    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();

    expect(opened, hasLength(1));
    expect(opened.single.path, 'rgroutinelab@gmail.com');
    final body = opened.single.queryParameters['body']!;
    expect(body, contains('1.2.3 (4)'));
    expect(body, contains('Test OS 1'));
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('without an email app it offers to copy the address', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpHome(tester, canOpen: false);

    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No email app could open'), findsOneWidget);

    await tester.tap(find.text('Copy address'));
    await tester.pumpAndSettle();
    expect(copied, 'rgroutinelab@gmail.com');
    expect(find.text('Address copied.'), findsOneWidget);
  });
}
