import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../design_tokens.dart';

/// The bar shown at the bottom of a list while rows are selected: how many
/// are picked on the left, the shared action icons on the right. It lives
/// in the body, not in the app bar, so the tab identity does not vanish
/// under the selection.
class SelectionBottomBar extends StatelessWidget {
  const SelectionBottomBar({
    super.key,
    required this.count,
    required this.child,
  });

  final int count;

  /// The action buttons (usually a [BulkSelectionBar]), kept right aligned.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  l10n.selectedCount(count),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onPrimaryContainer,
                      ),
                ),
              ),
              const Spacer(),
              child,
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}
