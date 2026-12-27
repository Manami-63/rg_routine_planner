import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/feedback_email.dart';

/// Opens a link in another app (the email app); false if none can. Tests
/// override it.
final emailLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// "1.0.0 (1)": the version and build of the app. Tests override it.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

/// The phone's system, e.g. "iOS Version 26.1 (Build 23B85)". Tests
/// override it.
final systemDescriptionProvider = Provider<String>(
  (ref) =>
      '${Platform.isIOS ? 'iOS' : 'Android'} '
      '${Platform.operatingSystemVersion}',
);

/// Opens an email to [feedbackAddress] with the app version filled in. If
/// no email app can take it (none set up), shows the address to copy.
Future<void> sendFeedback(BuildContext context, WidgetRef ref) async {
  String version;
  try {
    version = await ref.read(appVersionProvider.future);
  } on Object {
    version = 'unknown';
  }
  final uri = feedbackEmail(
    appVersion: version,
    system: ref.read(systemDescriptionProvider),
  );
  bool opened;
  try {
    opened = await ref.read(emailLauncherProvider)(uri);
  } on Object {
    opened = false;
  }
  if (opened || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Send feedback'),
      content: const Text(
        'No email app could open. Email us at $feedbackAddress, and '
        'mention your phone model and what you were doing.',
      ),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(const ClipboardData(text: feedbackAddress));
            Navigator.pop(context);
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Address copied.')));
          },
          child: const Text('Copy address'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
