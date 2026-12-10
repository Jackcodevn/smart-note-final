import 'package:flutter/material.dart';

/// Persistent warning shown on every screen until the email is verified.
class UnverifiedBanner extends StatelessWidget {
  const UnverifiedBanner({super.key, required this.verified, required this.onVerify});

  final bool verified;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    if (verified) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.errorContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.mark_email_unread_outlined, color: scheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your account is not verified yet. Please verify your email address.',
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
              TextButton(onPressed: onVerify, child: const Text('Verify now')),
            ],
          ),
        ),
      ),
    );
  }
}

/// Offline / pending-sync / sync-failure indicator.
class SyncBanner extends StatelessWidget {
  const SyncBanner({
    super.key,
    required this.online,
    required this.pending,
    required this.failed,
    required this.syncing,
    this.error,
    this.onRetry,
  });

  final bool online;
  final int pending;
  final int failed;
  final bool syncing;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    String? text;
    IconData icon = Icons.cloud_off;
    Color bg = scheme.surfaceContainerHighest;
    if (!online) {
      text = pending > 0
          ? 'You are offline. $pending change(s) will sync when you reconnect.'
          : 'You are offline. Showing notes saved on this device.';
    } else if (failed > 0 || (error != null && pending > 0)) {
      text = 'Sync problem: ${error ?? '$failed change(s) failed'}';
      icon = Icons.sync_problem;
      bg = scheme.errorContainer;
    } else if (pending > 0 && !syncing) {
      text = '$pending change(s) waiting to sync';
      icon = Icons.cloud_upload_outlined;
    }
    if (text == null) return const SizedBox.shrink();
    return Material(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
            if (online && onRetry != null && pending > 0)
              TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
