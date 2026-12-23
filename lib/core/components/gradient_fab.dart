import 'package:flutter/material.dart';

import '../design_tokens.dart';
import '../theme.dart';

/// The brand gradient action button: a real [FloatingActionButton] wrapped
/// in the aurora gradient with a matching shadow, so every primary action
/// in the app reads the same and keeps the FAB semantics and tooltip.
class GradientFab extends StatelessWidget {
  const GradientFab({
    super.key,
    required this.onPressed,
    required this.tooltip,
    required this.child,
  });

  final VoidCallback? onPressed;
  final String tooltip;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: AppRadius.mediumGeometry,
        boxShadow: AppShadows.floating(Theme.of(context).brightness),
      ),
      child: FloatingActionButton(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        highlightElevation: 0,
        tooltip: tooltip,
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}

/// The labelled twin of [GradientFab] for extended actions.
class GradientFabExtended extends StatelessWidget {
  const GradientFabExtended({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onPressed;
  final Widget icon;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: AppRadius.mediumGeometry,
        boxShadow: AppShadows.floating(Theme.of(context).brightness),
      ),
      child: FloatingActionButton.extended(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        highlightElevation: 0,
        onPressed: onPressed,
        icon: icon,
        label: label,
      ),
    );
  }
}
