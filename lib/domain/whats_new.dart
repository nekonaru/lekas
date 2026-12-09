/// Version gate for the "what's new" screen, pure. It appears once per
/// version for someone upgrading, never on a fresh install (no stored
/// version yet) and never twice for the same version.
library;

/// Key in the settings table holding the version the user last saw.
const String kWhatsNewSeenKey = 'whats_new_seen';

bool shouldShowWhatsNew({required String? seen, required String current}) {
  if (seen == null) return false;
  final trimmed = seen.trim();
  if (trimmed.isEmpty) return false;
  return trimmed != current;
}
