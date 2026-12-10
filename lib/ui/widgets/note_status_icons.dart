import 'package:flutter/material.dart';

import '../../data/models/note.dart';

/// Recognizable indicators for special notes. Each icon has a tooltip and a
/// semantic label so it is understandable with mouse, touch and screen readers.
class NoteStatusIcons extends StatelessWidget {
  const NoteStatusIcons({super.key, required this.note, this.size = 18});

  final Note note;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final icons = <Widget>[
      if (note.pinned && !note.isSharedWithMe) _icon(Icons.push_pin, 'Pinned', color),
      if (note.isShared)
        _icon(Icons.people_alt_outlined,
            note.isSharedWithMe ? 'Shared with you' : 'Shared with others', color),
      if (note.isLocked) _icon(Icons.lock_outline, 'Password protected', color),
      if (note.isReadOnly) _icon(Icons.visibility_outlined, 'View only', color),
      if (note.syncState == SyncState.pending)
        _icon(Icons.cloud_upload_outlined, 'Waiting to sync', color),
      if (note.syncState == SyncState.failed)
        _icon(Icons.sync_problem, 'Sync failed', Theme.of(context).colorScheme.error),
    ];
    if (icons.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 4, children: icons);
  }

  Widget _icon(IconData icon, String label, Color color) => Tooltip(
        message: label,
        child: Icon(icon, size: size, color: color, semanticLabel: label),
      );
}
