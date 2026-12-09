import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/core/biometric_channel.dart';

/// The native confirmation answers only yes or no; a missing platform (tests,
/// desktop) must read as unavailable instead of throwing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('lekas/biometric');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('availability and confirmation come from the native channel',
      () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'available') return true;
      if (call.method == 'authenticate') {
        return (call.arguments as Map)['title'] == 'Buka';
      }
      return null;
    });

    expect(await BiometricChannel.available(), isTrue);
    expect(
      await BiometricChannel.authenticate(title: 'Buka', subtitle: 'Sidik'),
      isTrue,
    );
    expect(
      await BiometricChannel.authenticate(title: 'Lain', subtitle: 'Sidik'),
      isFalse,
    );
    expect(calls.map((call) => call.method),
        ['available', 'authenticate', 'authenticate']);
  });

  test('no native handler reads as unavailable, never throws', () async {
    expect(await BiometricChannel.available(), isFalse);
    expect(
      await BiometricChannel.authenticate(title: 'Buka', subtitle: 'Sidik'),
      isFalse,
    );
  });
}
