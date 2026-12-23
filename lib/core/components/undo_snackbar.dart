import 'dart:async';

import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

/// The undo snackbar: one banner at a time, gone after five seconds.
///
/// Two habits used to make it feel stuck: a new banner queued behind the
/// old one instead of replacing it (so the banner stayed on screen for one
/// more full duration), and in this Flutter version a banner with an action
/// never closed on the built-in timer alone. Both are fixed here: the
/// current banner is removed first so the newest undo is always the one on
/// screen, and a five second timer hides it again so the banner always
/// clears, action or not.
class UndoSnackbar {
  static Timer? _closeTimer;

  static void show(BuildContext context, String message, VoidCallback onUndo) {
    showOnMessenger(
      ScaffoldMessenger.of(context),
      AppLocalizations.of(context)!.undo,
      message,
      onUndo,
    );
  }

  /// Same banner, shown from a messenger the caller captured before
  /// popping: after a pop the detail context is gone, but the root
  /// messenger still outlives it, so the undo survives the navigation.
  static void showOnMessenger(
    ScaffoldMessengerState messenger,
    String undoLabel,
    String message,
    VoidCallback onUndo,
  ) {
    messenger.removeCurrentSnackBar();
    final colors = Theme.of(messenger.context).colorScheme;
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: colors.inversePrimary,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: undoLabel,
          onPressed: onUndo,
        ),
      ),
    );
    // A newer banner cancels this timer, so it can only hide the newest
    // one. Hiding while nothing is shown is a no-op, so a banner closed
    // earlier (undo tap, swipe) is harmless too.
    _closeTimer?.cancel();
    _closeTimer = Timer(const Duration(seconds: 5), () {
      // The messenger can be gone if its route was already disposed.
      if (messenger.mounted) messenger.hideCurrentSnackBar();
    });
  }
}
