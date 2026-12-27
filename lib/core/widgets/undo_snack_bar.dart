import 'package:flutter/material.dart';

/// How long the Undo offer stays after removing something.
const undoSnackBarDuration = Duration(seconds: 5);

/// Shows "[message]" with an Undo button that calls [undo], replacing any
/// snack bar already showing (so only the latest removal can be undone).
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback undo,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: undoSnackBarDuration,
        // With an action a snack bar stays until dismissed by default.
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}
