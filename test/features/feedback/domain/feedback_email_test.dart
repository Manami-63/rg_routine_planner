import 'package:flutter_test/flutter_test.dart';
import 'package:rg_routine_planner/features/feedback/domain/feedback_email.dart';

void main() {
  test('the feedback email names the app version and system', () {
    final uri = feedbackEmail(appVersion: '1.0.0 (1)', system: 'iOS 26.1');

    expect(uri.scheme, 'mailto');
    expect(uri.path, 'rgroutinelab@gmail.com');
    expect(uri.queryParameters['subject'], 'RG Routine Lab feedback');
    final body = uri.queryParameters['body']!;
    expect(body, contains('App: RG Routine Lab 1.0.0 (1)'));
    expect(body, contains('System: iOS 26.1'));
    // Spaces are %20, not "+", which some email apps show as it is.
    expect(uri.toString(), isNot(contains('+')));
  });
}
