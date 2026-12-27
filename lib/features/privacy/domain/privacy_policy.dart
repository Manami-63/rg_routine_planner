/// How a part of the privacy policy is shown.
enum PolicyPart { heading, paragraph, bullet }

/// The privacy policy shown in the app, so it can be read offline (the app
/// has no internet permission). The same text as `docs/privacy.html`, the
/// web page for the stores: change both together (a test compares them).
const privacyPolicy = <(PolicyPart, String)>[
  (PolicyPart.paragraph, 'Effective 27 December 2026'),
  (
    PolicyPart.paragraph,
    'RG Routine Lab does not collect, store or share any of your '
        'personal data. Everything you create stays on your device.',
  ),
  (PolicyPart.heading, 'Who we are'),
  (
    PolicyPart.paragraph,
    'RG Routine Lab is an app for rhythmic gymnastics gymnasts and '
        'coaches, made by Saito Works. Contact details are at the end of '
        'this policy.',
  ),
  (PolicyPart.heading, 'What the app collects'),
  (
    PolicyPart.paragraph,
    'Nothing. The app has no account or login, no advertising, no '
        'analytics, no crash reporting and no tracking. It does not use '
        'the internet at all: it does not even ask for permission to '
        'connect to it.',
  ),
  (PolicyPart.heading, 'What stays on your device'),
  (
    PolicyPart.paragraph,
    'To work, the app saves the following on your device only:',
  ),
  (
    PolicyPart.bullet,
    'Your routines: names, notes, apparatus, level, the elements you '
        'choose, music times and floor locations.',
  ),
  (
    PolicyPart.bullet,
    'Copies of music files you add to a routine, so they keep playing '
        'even if you move or delete the original.',
  ),
  (
    PolicyPart.bullet,
    'Small settings: that you have seen the welcome screen, whether '
        'the step-by-step guide is on, and which routine it is guiding.',
  ),
  (
    PolicyPart.paragraph,
    'We cannot see any of this. Deleting a routine deletes its music '
        'copy, and uninstalling the app deletes everything it saved. Your '
        "device's own backups (for example iCloud or Google backup) may "
        "include the app's data, under your device's settings. On Android, "
        "the app leaves music files out of Google's cloud backup.",
  ),
  (PolicyPart.heading, 'Files you choose'),
  (
    PolicyPart.paragraph,
    'When you add music, import a routine or restore a backup, you '
        "pick the file yourself in your device's file picker, or open it "
        'with the app from another app. The app only reads that file. It '
        'does not access your photos, contacts, camera, microphone or '
        'location.',
  ),
  (PolicyPart.heading, 'Sharing and backing up routines'),
  (
    PolicyPart.paragraph,
    'Only when you tap Share or Back up all routines, the app creates '
        'a file with that routine, or with all your routines (and, if you '
        "choose, their music), and hands it to your device's share sheet. "
        'You decide where it goes: for example Messages, email, AirDrop or '
        'your own cloud storage. The app or service you send it to handles '
        'it under its own privacy policy. A temporary copy can stay in the '
        "app's temporary storage until your device clears it or you "
        'uninstall the app. Files you receive from others are imported on '
        'your device.',
  ),
  (PolicyPart.heading, 'Sending feedback'),
  (
    PolicyPart.paragraph,
    'Only when you tap Send feedback, the app opens your own email app '
        "with a message to us, with the app version and your device's "
        'system version filled in. You can change anything before sending, '
        'and nothing is sent unless you send it yourself. We use what you '
        'send only to answer you and to improve the app.',
  ),
  (PolicyPart.heading, 'Children'),
  (
    PolicyPart.paragraph,
    'Many gymnasts are children. Because the app collects no personal '
        'information from anyone, it collects none from children either.',
  ),
  (PolicyPart.heading, 'Changes'),
  (
    PolicyPart.paragraph,
    'If the app ever changes how it handles data (for example, if '
        'optional online features are added), this policy will be updated '
        'before that version is released, and the effective date at the '
        'top will change.',
  ),
  (PolicyPart.heading, 'Contact'),
  (PolicyPart.paragraph, 'Questions about this policy: rgroutinelab@gmail.com'),
];
