/// Where feedback goes; the same address as the support page and the
/// privacy policy.
const feedbackAddress = 'rgroutinelab@gmail.com';

/// A `mailto:` link for feedback, with the app version and system filled
/// in so a reply does not have to ask. The user sees all of it in their
/// email app and sends it themselves.
Uri feedbackEmail({required String appVersion, required String system}) {
  final body = [
    'What happened, or your idea:',
    '',
    '',
    '---',
    'App: RG Routine Lab $appVersion',
    'System: $system',
    'Phone model: ',
  ].join('\n');
  // Encoded by hand: Uri.queryParameters writes spaces as "+", which some
  // email apps show as they are.
  return Uri.parse(
    'mailto:$feedbackAddress'
    '?subject=${Uri.encodeComponent('RG Routine Lab feedback')}'
    '&body=${Uri.encodeComponent(body)}',
  );
}
