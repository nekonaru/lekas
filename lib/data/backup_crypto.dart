import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Thrown when a password protected backup cannot be opened: a wrong
/// password or a damaged file are deliberately the same answer, so the
/// file never leaks which one it was.
class BackupPasswordException implements Exception {
  const BackupPasswordException();

  @override
  String toString() => 'BackupPasswordException';
}

/// Password protection for a backup file, pure and offline.
///
/// PBKDF2-HMAC-SHA256 turns the password and a random salt into a 256 bit
/// key; AES-GCM then encrypts and authenticates the JSON with a random
/// nonce. The envelope is `LKSA1 | salt | nonce | ciphertext + tag`, so a
/// later version can change the scheme without guessing.
class BackupCrypto {
  BackupCrypto._();

  static const int iterations = 120000;
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int keyLength = 32;
  static const int macBits = 128;
  static const List<int> magic = [0x4C, 0x4B, 0x53, 0x41, 0x31];

  static Uint8List encrypt({
    required List<int> plain,
    required String password,
    Random? random,
  }) {
    final source = random ?? Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(saltLength, (_) => source.nextInt(256)),
    );
    final nonce = Uint8List.fromList(
      List<int>.generate(nonceLength, (_) => source.nextInt(256)),
    );
    final key = _deriveKey(password, salt);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(
          KeyParameter(key),
          macBits,
          nonce,
          Uint8List(0),
        ),
      );
    final sealed = cipher.process(Uint8List.fromList(plain));
    return Uint8List.fromList([...magic, ...salt, ...nonce, ...sealed]);
  }

  /// Reverses [encrypt]. Throws [BackupPasswordException] on a wrong
  /// password, a truncated file or a tampered byte.
  static Uint8List decrypt({
    required List<int> envelope,
    required String password,
  }) {
    final headerLength = magic.length + saltLength + nonceLength;
    if (envelope.length <= headerLength) {
      throw const BackupPasswordException();
    }
    for (var i = 0; i < magic.length; i++) {
      if (envelope[i] != magic[i]) throw const BackupPasswordException();
    }
    final salt = Uint8List.fromList(
      envelope.sublist(magic.length, magic.length + saltLength),
    );
    final nonce = Uint8List.fromList(
      envelope.sublist(
        magic.length + saltLength,
        headerLength,
      ),
    );
    final sealed = Uint8List.fromList(envelope.sublist(headerLength));
    final key = _deriveKey(password, salt);
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(
          KeyParameter(key),
          macBits,
          nonce,
          Uint8List(0),
        ),
      );
    try {
      return cipher.process(sealed);
    } catch (_) {
      // InvalidCipherTextException on a bad tag: one opaque answer.
      throw const BackupPasswordException();
    }
  }

  /// True when the bytes start with the envelope marker.
  static bool looksEncrypted(List<int> bytes) {
    if (bytes.length < magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[i] != magic[i]) return false;
    }
    return true;
  }

  static Uint8List _deriveKey(String password, Uint8List salt) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, iterations, keyLength));
    // UTF-8 bytes, not UTF-16 code units truncated to 8 bits: otherwise
    // different non-ASCII passwords could derive the same key.
    return derivator.process(
      Uint8List.fromList(utf8.encode(password)),
    );
  }
}
