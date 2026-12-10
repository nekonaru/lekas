import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/crash_log.dart';

/// The crash log is best effort: it records, caps and clears, and never
/// throws into a crashing app.
void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('lekas_crash_test');
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('records newest first and reads back', () async {
    await appendCrashLog(
      StateError('first'),
      StackTrace.current,
      at: DateTime(2026, 12, 10, 8),
      directory: temp,
    );
    await appendCrashLog(
      StateError('second'),
      StackTrace.current,
      at: DateTime(2026, 12, 10, 9),
      directory: temp,
    );
    final text = await readCrashLog(directory: temp);
    expect(text, contains('second'));
    expect(text!.indexOf('second'), lessThan(text.indexOf('first')));
  });

  test('stays under the size cap', () async {
    await appendCrashLog(
      StateError('x' * 20000),
      StackTrace.empty,
      directory: temp,
    );
    final text = await readCrashLog(directory: temp);
    expect(text!.length, lessThanOrEqualTo(kMaxCrashLogLength));
  });

  test('clears, and an empty log reads null', () async {
    await appendCrashLog(StateError('x'), StackTrace.empty, directory: temp);
    await clearCrashLog(directory: temp);
    expect(await readCrashLog(directory: temp), isNull);
  });
}
