/// Version gate for the "what's new" screen, pure. It appears once per
/// version for someone upgrading, never twice for the same version, and
/// a fresh install seeds the key when setup ends so it never sees it.
library;

/// Key in the settings table holding the version the user last saw.
const String kWhatsNewSeenKey = 'whats_new_seen';

bool shouldShowWhatsNew({required String? seen, required String current}) {
  final trimmed = seen?.trim() ?? '';
  // No key means an install from before the feature (a fresh install
  // writes the key at the end of setup), so this is an upgrade.
  return trimmed != current;
}
