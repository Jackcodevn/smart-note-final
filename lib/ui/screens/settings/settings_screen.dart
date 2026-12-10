import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/errors.dart';
import '../../../data/models/user_preferences.dart';
import '../../../state/notes_controller.dart';
import '../../../state/prefs_controller.dart';
import '../../../state/profile_controller.dart';
import '../../../state/providers.dart';
import '../../widgets/state_views.dart';
import '../../widgets/user_avatar.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsControllerProvider);
    final profile = ref.watch(profileControllerProvider).valueOrNull;
    final notes = ref.watch(notesControllerProvider);
    final update = ref.read(prefsControllerProvider.notifier).update;
    final theme = Theme.of(context);

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            children: [
              ListTile(
                leading: UserAvatar(profile: profile),
                title: Text(profile?.displayName.isNotEmpty == true ? profile!.displayName : 'Your profile'),
                subtitle: Text(profile?.email ?? ''),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/profile'),
              ),
              ListTile(
                leading: const Icon(Icons.password),
                title: const Text('Change password'),
                onTap: () => context.push('/change-password'),
              ),
              section('Appearance'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('System')),
                    ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Dark')),
                  ],
                  selected: {prefs.themeMode},
                  onSelectionChanged: (s) => update((p) => p.copyWith(themeMode: s.first)),
                ),
              ),
              ListTile(
                title: const Text('Note font size'),
                subtitle: Slider(
                  value: prefs.noteFontSize,
                  min: 12,
                  max: 28,
                  divisions: 8,
                  label: prefs.noteFontSize.round().toString(),
                  semanticFormatterCallback: (v) => 'Font size ${v.round()}',
                  onChanged: (v) => update((p) => p.copyWith(noteFontSize: v)),
                ),
                trailing: Text('${prefs.noteFontSize.round()}'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text('Preview text in your notes', style: TextStyle(fontSize: prefs.noteFontSize)),
              ),
              ListTile(
                title: const Text('Default color for new notes'),
                trailing: Wrap(spacing: 6, children: [
                  for (var i = -1; i < NoteColors.count; i++)
                    Tooltip(
                      message: i < 0 ? 'None' : NoteColors.names[i],
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => update((p) => i < 0 ? p.copyWith(clearDefaultColor: true) : p.copyWith(defaultColor: i)),
                        child: CircleAvatar(
                          radius: (prefs.defaultColor ?? -1) == i ? 14 : 11,
                          backgroundColor: NoteColors.of(i, theme.brightness) ?? theme.colorScheme.surfaceContainerHighest,
                          child: i < 0 ? const Icon(Icons.block, size: 14) : null,
                        ),
                      ),
                    ),
                ]),
              ),
              section('Notes'),
              SwitchListTile(
                title: const Text('Show notes as a grid'),
                subtitle: const Text('Turn off for list view'),
                value: prefs.viewMode == NoteViewMode.grid,
                onChanged: (v) => update((p) => p.copyWith(viewMode: v ? NoteViewMode.grid : NoteViewMode.list)),
              ),
              ListTile(
                title: const Text('Sort notes by'),
                trailing: DropdownButton<NoteSortBy>(
                  value: prefs.sortBy,
                  onChanged: (v) => v == null ? null : update((p) => p.copyWith(sortBy: v)),
                  items: const [
                    DropdownMenuItem(value: NoteSortBy.updated, child: Text('Last modified')),
                    DropdownMenuItem(value: NoteSortBy.created, child: Text('Date created')),
                  ],
                ),
              ),
              section('Sync'),
              ListTile(
                leading: Icon(notes.online ? Icons.cloud_done_outlined : Icons.cloud_off),
                title: Text(notes.online ? 'Online' : 'Offline'),
                subtitle: Text([
                  '${notes.pendingCount} change(s) waiting',
                  if (notes.lastSyncedAt != null) 'last synced ${DateFormat.Hms().format(notes.lastSyncedAt!)}',
                  if (notes.lastError != null) notes.lastError!,
                ].join(' · ')),
                trailing: notes.syncing
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(
                        onPressed: notes.online ? () => ref.read(notesControllerProvider.notifier).syncNow() : null,
                        child: const Text('Sync now'),
                      ),
              ),
              const Divider(height: 32),
              ListTile(
                leading: Icon(Icons.logout, color: theme.colorScheme.error),
                title: Text('Sign out', style: TextStyle(color: theme.colorScheme.error)),
                onTap: () async {
                  final pending = notes.pendingCount;
                  final ok = await confirmDialog(
                    context,
                    title: 'Sign out?',
                    message: pending > 0
                        ? '$pending change(s) have not been synced yet. They stay on this device and sync when you sign in again.'
                        : 'You can sign back in at any time.',
                    confirmLabel: 'Sign out',
                  );
                  if (!ok) return;
                  try {
                    await ref.read(authApiProvider).signOut();
                  } catch (e) {
                    if (context.mounted) showMessage(context, friendlyError(e), error: true);
                  }
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
