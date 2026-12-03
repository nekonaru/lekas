import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/app_failure.dart';

void main() {
  test('a known failure type passes through, unknown becomes AppUnknownFailure',
      () {
    const notFound = AppNotFound('gone');
    expect(asAppFailure(notFound), same(notFound));
    final unknown = asAppFailure(StateError('boom'));
    expect(unknown, isA<AppUnknownFailure>());
    expect(unknown.message, contains('boom'));
  });

  test('runCatching returns AppOk on success and AppErr on throw', () async {
    final ok = await runCatching(() async => 42);
    expect(ok, isA<AppOk<int>>());
    expect((ok as AppOk<int>).value, 42);

    final err = await runCatching<int>(() async => throw const AppInvalidData('x'));
    expect(err, isA<AppErr<int>>());
    expect((err as AppErr<int>).failure, isA<AppInvalidData>());
  });
}
