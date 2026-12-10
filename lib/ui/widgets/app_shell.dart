import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../state/notes_controller.dart';
import '../../state/profile_controller.dart';
import '../../state/providers.dart';
import 'banners.dart';
import 'state_views.dart';
import 'user_avatar.dart';

class _Destination {
  const _Destination(this.path, this.icon, this.selectedIcon, this.label);
  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

const _destinations = [
  _Destination('/', Icons.sticky_note_2_outlined, Icons.sticky_note_2, 'Notes'),
  _Destination('/shared', Icons.people_alt_outlined, Icons.people_alt, 'Shared'),
  _Destination('/ask', Icons.auto_awesome_outlined, Icons.auto_awesome, 'Ask AI'),
  _Destination('/labels', Icons.label_outline, Icons.label, 'Labels'),
  _Destination('/settings', Icons.settings_outlined, Icons.settings, 'Settings'),
];

/// Realtime "note shared with you" notifications while signed in.
final notificationsListenerProvider = Provider<void>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return;
  final cancel = ref.watch(realtimeRemoteProvider).watchNotifications(uid, (message) {
    ref.read(incomingNotificationProvider.notifier).state = message;
    ref.read(notesControllerProvider.notifier).syncNow();
  });
  ref.onDispose(cancel);
});

/// Adaptive navigation: bottom bar on phones, rail on tablets, extended rail
/// on desktop/web. Hosts the global verification and sync banners.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  int get _index {
    final i = _destinations.indexWhere((d) => d.path != '/' && location.startsWith(d.path));
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(notificationsListenerProvider);
    ref.listen<String?>(incomingNotificationProvider, (_, message) {
      if (message != null && message.isNotEmpty) showMessage(context, message);
    });

    final profile = ref.watch(profileControllerProvider).valueOrNull;
    final notes = ref.watch(notesControllerProvider);
    final banners = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        UnverifiedBanner(
          verified: profile?.emailVerified ?? true,
          onVerify: () => context.push('/verify-email'),
        ),
        SyncBanner(
          online: notes.online,
          pending: notes.pendingCount,
          failed: notes.failedCount,
          syncing: notes.syncing,
          error: notes.lastError,
          onRetry: () => ref.read(notesControllerProvider.notifier).syncNow(),
        ),
      ],
    );
    final body = Column(children: [banners, Expanded(child: child)]);

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      if (width < Breakpoints.compact) {
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => context.go(_destinations[i].path),
            destinations: [
              for (final d in _destinations)
                NavigationDestination(
                    icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
            ],
          ),
        );
      }
      final extended = width >= Breakpoints.expanded;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: extended,
              selectedIndex: _index,
              labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              onDestinationSelected: (i) => context.go(_destinations[i].path),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Tooltip(
                  message: 'Profile',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.push('/profile'),
                    child: UserAvatar(profile: profile, radius: 22),
                  ),
                ),
              ),
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                      icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: Text(d.label)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    });
  }
}
