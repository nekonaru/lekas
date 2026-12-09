/// Thin wrapper over the native `lekas/biometric` channel. The native side
/// shows Android's own device credential screen (biometric, PIN, pattern or
/// password) and answers only yes or no; no secret ever crosses the channel.
library;

import 'package:flutter/services.dart';

class BiometricChannel {
  BiometricChannel._();

  static const MethodChannel _channel = MethodChannel('lekas/biometric');

  /// True when the device has a screen lock or an enrolled biometric.
  /// A missing plugin (tests, desktop) answers false.
  static Future<bool> available() async {
    try {
      return await _channel.invokeMethod<bool>('available') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens the system confirmation. Resolves true only after it succeeded.
  static Future<bool> authenticate({
    required String title,
    required String subtitle,
  }) async {
    try {
      return await _channel.invokeMethod<bool>('authenticate', {
            'title': title,
            'subtitle': subtitle,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
