import 'package:flutter_test/flutter_test.dart';
import 'package:lekas/domain/settings_resolver.dart';

void main() {
  test('a stored value wins over the default; missing uses the default', () {
    expect(resolveSetting('kkm', '80'), '80');
    expect(resolveSetting('kkm', null), '75');
    expect(resolveSetting('unknown_key', null), '');
    expect(resolveSetting('unknown_key', 'x'), 'x');
  });

  test('int and bool resolution fall back safely', () {
    expect(resolveIntSetting('kkm', 'abc', 75), 75);
    expect(resolveIntSetting('kkm', '88', 75), 88);
    expect(resolveBoolSetting('summary_morning_enabled', null), isTrue);
    expect(resolveBoolSetting('summary_morning_enabled', '0'), isFalse);
    expect(resolveBoolSetting('summary_morning_enabled', 'false'), isFalse);
    expect(resolveBoolSetting('x', null, defaultOn: false), isFalse);
  });

  test('migrateSettings stamps the schema version and keeps data', () {
    final migrated = migrateSettings({'kkm': '70'}, 0);
    expect(migrated['kkm'], '70');
    expect(migrated[kSettingsVersionKey], kSettingsSchemaVersion.toString());
  });
}
