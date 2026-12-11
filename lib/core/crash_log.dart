import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// A small local crash log, newest first. Nothing leaves the phone: the file
/// exists so a user can copy one when they report a bug.

const int kMaxCrashLogLength = 16 * 1024;
const String kCrashLogName = 'lekas_crash.log';

/// Serializes the read-modify-write: two errors in the same turn used to
/// both read the old text and the last write won, losing one entry.
Future<void> _writeQueue = Future<void>.value();

/// Appends one crash to the log, trimming the oldest text beyond the cap.
/// Best effort: a crash log failure must never become a second crash.
Future<void> appendCrashLog(
  Object error,
  StackTrace stack, {
  DateTime? at,
  Directory? directory,
}) {
  final next = _writeQueue.then(
    (_) => _append(error, stack, at: at, directory: directory),
  );
  // Keep the chain usable after a failed write.
  _writeQueue = next.catchError((Object _) {});
  return next;
}

Future<void> _append(
  Object error,
  StackTrace stack, {
  DateTime? at,
  Directory? directory,
}) async {
  try {
    final base = directory ?? await getApplicationDocumentsDirectory();
    final file = File('${base.path}/$kCrashLogName');
    final stamp = (at ?? DateTime.now()).toIso8601String();
    final existing = file.existsSync() ? await file.readAsString() : '';
    var next = '[$stamp] $error\n$stack\n\n$existing';
    if (next.length > kMaxCrashLogLength) {
      next = next.substring(0, kMaxCrashLogLength);
      // Never cut a surrogate pair in half.
      final last = next.codeUnitAt(next.length - 1);
      if (last >= 0xD800 && last <= 0xDBFF) {
        next = next.substring(0, next.length - 1);
      }
    }
    await file.writeAsString(next);
  } catch (_) {
    // Never let the logger throw.
  }
}

File _logFile(Directory base) => File('${base.path}/$kCrashLogName');

/// Reads the log, or null when nothing was ever recorded.
Future<String?> readCrashLog({Directory? directory}) async {
  try {
    final base = directory ?? await getApplicationDocumentsDirectory();
    final file = _logFile(base);
    if (!await file.exists()) return null;
    return await file.readAsString();
  } catch (_) {
    return null;
  }
}

Future<void> clearCrashLog({Directory? directory}) async {
  try {
    final base = directory ?? await getApplicationDocumentsDirectory();
    final file = _logFile(base);
    if (await file.exists()) await file.delete();
  } catch (_) {
    // Ignored: an undeletable log is only a nuisance.
  }
}

/// Installs the global handlers. Called once from main before runApp.
void installCrashHandlers() {
  FlutterError.onError = (details) {
    // Keep the usual console dump in debug builds, then record it.
    FlutterError.presentError(details);
    unawaited(appendCrashLog(
      details.exception,
      details.stack ?? StackTrace.empty,
    ));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(appendCrashLog(error, stack));
    // Handled: keep the app alive instead of letting the error escape.
    return true;
  };
}
