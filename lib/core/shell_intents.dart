/// In-app actions requested by a shortcut or deep link while the shell is
/// already running. The shell listens, acts once, and clears the value.
///
/// Kept as a plain [ValueNotifier] outside Riverpod so the Navigator route
/// handler (which has no Ref) can set it.
library;

import 'package:flutter/foundation.dart';

enum ShellIntent {
  today,
  spaces,
  semester,
  calendar,
  settings,
  cards,
  quickAdd,
}

final ValueNotifier<ShellIntent?> shellIntent =
    ValueNotifier<ShellIntent?>(null);
