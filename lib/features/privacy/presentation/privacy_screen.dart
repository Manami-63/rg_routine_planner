import 'package:flutter/material.dart';

import '../domain/privacy_policy.dart';

/// The privacy policy, opened from Home. Google Play asks for it inside the
/// app as well as on the store page.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      // Selectable, so the contact address can be copied.
      body: SelectionArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (part, content) in privacyPolicy)
                  switch (part) {
                    PolicyPart.heading => Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 4),
                      child: Semantics(
                        header: true,
                        child: Text(content, style: text.titleMedium),
                      ),
                    ),
                    PolicyPart.paragraph => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(content, style: text.bodyMedium),
                    ),
                    PolicyPart.bullet => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('•  ', style: text.bodyMedium),
                          Expanded(
                            child: Text(content, style: text.bodyMedium),
                          ),
                        ],
                      ),
                    ),
                  },
              ],
            ),
          ),
        ),
      ),
    );
  }
}
