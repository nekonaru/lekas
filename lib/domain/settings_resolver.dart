/// Versioned settings keys and a single default resolver, pure. Defaults
/// live in one place so changing a default does not require a data
/// migration; a stored value always wins over the default. `migrateSettings`
/// renames or drops keys when `kSettingsSchemaVersion` is bumped.
library;

const int kSettingsSchemaVersion = 1;
const String kSettingsVersionKey = 'settings_schema_version';

/// Known keys with their defaults. Unknown keys pass through untouched.
const Map<String, String> kSettingsDefaults = {
  'language': 'id',
  'kkm': '75',
  'reminder_intensity': 'normal',
  'notification_budget': '8',
  'summary_morning_enabled': '1',
  'summary_evening_enabled': '1',
  'summary_weekly_enabled': '1',
  'overdue_digest_enabled': '1',
  'weekly_task_goal': '20',
  'weekly_focus_goal': '300',
  'gpa_target': '3.5',
};

String resolveSetting(String key, String? stored) =>
    stored ?? kSettingsDefaults[key] ?? '';

int resolveIntSetting(String key, String? stored, int fallback) =>
    int.tryParse(stored ?? kSettingsDefaults[key] ?? '') ?? fallback;

/// Reads a boolean where `1`/`true` means on and a stored `0`/`false`
/// means off; a missing value uses [defaultOn].
bool resolveBoolSetting(String key, String? stored, {bool defaultOn = true}) {
  final raw = (stored ?? kSettingsDefaults[key])?.trim().toLowerCase();
  if (raw == null || raw.isEmpty) return defaultOn;
  if (raw == '0' || raw == 'false') return false;
  if (raw == '1' || raw == 'true') return true;
  return defaultOn;
}

/// Applies schema migrations to a raw key/value map. Version 1 is the first
/// versioned store; nothing to rewrite yet, but the hook is here so a future
/// rename or dropped default has one place to live.
Map<String, String> migrateSettings(Map<String, String> raw, int fromVersion) {
  final result = Map<String, String>.from(raw);
  // Future: if (fromVersion < 2) { result['new'] = result.remove('old') ?? ... }
  result[kSettingsVersionKey] = kSettingsSchemaVersion.toString();
  return result;
}
