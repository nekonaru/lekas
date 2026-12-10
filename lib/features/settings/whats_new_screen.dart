import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// One short card per new capability, shown once after an update. Content
/// comes from the localization files, so it stays in sync with both
/// languages and never invents a feature.
class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key});

  /// The highlights of the current release, in display order. Updated with
  /// every release; a fresh install never sees the screen.
  static List<String> highlights(AppLocalizations l10n) => [
        l10n.whatsNewSearch,
        l10n.whatsNewJournal,
        l10n.whatsNewArchive,
        l10n.whatsNewHabitSchedule,
        l10n.whatsNewSecureBackup,
        l10n.whatsNewPolish,
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final lines = highlights(l10n);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.whatsNewTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.brandGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'v$appVersion',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.whatsNewHeadline,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < lines.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(lines[index]),
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.whatsNewContinue),
          ),
        ],
      ),
    );
  }
}
