import '../domain/settings_resolver.dart';
import 'database.dart';

class SettingsRepository {
  final AppDatabase db;
  SettingsRepository(this.db);

  Future<String?> get(String key) async {
    final row = await (db.select(db.settings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> set(String key, String value) async {
    await db.customStatement('''
      INSERT INTO settings (key, value) VALUES (?, ?)
      ON CONFLICT(key) DO UPDATE SET value = excluded.value
    ''', [key, value]);
  }

  Future<String> getLanguage() async {
    final value = await get('language');
    return resolveSetting('language', value);
  }

  Future<void> setLanguage(String language) async {
    await set('language', language);
  }

  Future<bool> getDarkMode() async {
    final value = await get('dark_mode');
    return value == 'true';
  }

  Future<void> setDarkMode(bool enabled) async {
    await set('dark_mode', enabled ? 'true' : 'false');
  }

  /// Reads every key, applies versioned migrations and writes any renamed or
  /// dropped keys back. Run once at startup; idempotent.
  Future<void> migrateStoredSettings() async {
    final rows = await db.select(db.settings).get();
    final raw = {for (final row in rows) row.key: row.value ?? ''};
    final fromVersion =
        int.tryParse(raw[kSettingsVersionKey] ?? '') ?? 0;
    final migrated = migrateSettings(raw, fromVersion);
    for (final entry in migrated.entries) {
      if (raw[entry.key] != entry.value) {
        await set(entry.key, entry.value);
      }
    }
  }
}
