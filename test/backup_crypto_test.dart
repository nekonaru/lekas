import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/data/backup_crypto.dart';

/// Encrypted backups: a round trip works, and a wrong password or one
/// flipped byte is refused with the same opaque error.
void main() {
  final payload = Uint8List.fromList(
    utf8.encode('{"version":"1.0","tasks":[]}'),
  );

  test('a password round trip returns the exact bytes', () {
    final envelope = BackupCrypto.encrypt(
      plain: payload,
      password: 'rahasia',
    );
    expect(BackupCrypto.looksEncrypted(envelope), isTrue);
    expect(envelope.length, greaterThan(payload.length));
    // Nothing readable leaks into the envelope.
    expect(utf8.decode(envelope, allowMalformed: true), isNot(contains('tasks')));
    final opened = BackupCrypto.decrypt(
      envelope: envelope,
      password: 'rahasia',
    );
    expect(opened, payload);
  });

  test('two encryptions of the same input differ (random salt and nonce)', () {
    final first = BackupCrypto.encrypt(plain: payload, password: 'x');
    final second = BackupCrypto.encrypt(plain: payload, password: 'x');
    expect(first, isNot(second));
  });

  test('a wrong password is refused', () {
    final envelope = BackupCrypto.encrypt(plain: payload, password: 'benar');
    expect(
      () => BackupCrypto.decrypt(envelope: envelope, password: 'salah'),
      throwsA(isA<BackupPasswordException>()),
    );
  });

  test('a tampered byte is refused', () {
    final envelope = BackupCrypto.encrypt(plain: payload, password: 'benar');
    final tampered = Uint8List.fromList(envelope);
    tampered[tampered.length - 1] ^= 0x01;
    expect(
      () => BackupCrypto.decrypt(envelope: tampered, password: 'benar'),
      throwsA(isA<BackupPasswordException>()),
    );
  });

  test('a truncated or foreign file is refused', () {
    expect(
      () => BackupCrypto.decrypt(envelope: [1, 2, 3], password: 'x'),
      throwsA(isA<BackupPasswordException>()),
    );
    expect(BackupCrypto.looksEncrypted([1, 2, 3]), isFalse);
  });
}
