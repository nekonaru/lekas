import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/biometric_channel.dart';
import '../core/components/lekas_logo.dart';
import '../core/design_tokens.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';

/// The gate that appears when the app lock is on: the brand band, a hint
/// and a PIN field. A wrong PIN shows the error and stays; there is no
/// way past the gate except the right PIN.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  final _controller = TextEditingController();
  bool _busy = false;
  bool _wrong = false;
  bool _deviceUnlock = false;

  @override
  void initState() {
    super.initState();
    // Only offered when the phone has a screen lock or biometric: the
    // native side draws the confirmation, the app gets a yes or no.
    BiometricChannel.available().then((value) {
      if (mounted) setState(() => _deviceUnlock = value);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _tryDeviceUnlock() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final ok = await BiometricChannel.authenticate(
      title: l10n.unlockTitle,
      subtitle: l10n.biometricUnlock,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) widget.onUnlock();
  }

  /// The gate credential: only the right PIN opens the app. Wrong guesses
  /// answer with the error message and a cleared field.
  Future<void> _tryPin() async {
    if (_busy) return;
    final pin = _controller.text;
    setState(() {
      _busy = true;
      _wrong = false;
    });
    final ok = await ref.read(lockServiceProvider).verify(pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _wrong = !ok;
    });
    if (ok) {
      widget.onUnlock();
    } else {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.aurora),
        child: SafeArea(
          child: Center(
            // Scrolls instead of overflowing: the gate must stay usable in
            // landscape, split screen and at large font scales.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const LekasLogo(size: 72),
                      ),
                    ),
                    const SizedBox(height: 30),
                    // Everything that carries meaning lives on a solid card,
                    // so no text ever sits directly on the gradient.
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadius.heroGeometry,
                        boxShadow: AppShadows.floating(
                          Theme.of(context).brightness,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.unlockTitle,
                            style: text.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.appLockMethod,
                            style: text.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _controller,
                            autofocus: true,
                            obscureText: true,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            textAlign: TextAlign.center,
                            decoration: InputDecoration(
                              labelText: l10n.pinLabel,
                              prefixIcon: Icon(
                                Icons.lock_outline_rounded,
                                color: _wrong ? colors.error : null,
                              ),
                              errorText: _wrong ? l10n.wrongPin : null,
                              counter: const SizedBox.shrink(),
                            ),
                            onSubmitted: (_) => _tryPin(),
                            onChanged: (_) {
                              if (_wrong) setState(() => _wrong = false);
                            },
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _busy ? null : _tryPin,
                            child: Text(l10n.unlockLabel),
                          ),
                          if (_deviceUnlock) ...[
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: _busy ? null : _tryDeviceUnlock,
                              icon: const Icon(Icons.fingerprint),
                              label: Text(l10n.biometricUnlock),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
