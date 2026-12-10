import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/label.dart';
import '../../data/models/note.dart';
import 'note_status_icons.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.labels,
    required this.onTap,
    this.listMode = false,
    this.fontSize = 16,
  });

  final Note note;
  final List<Label> labels;
  final VoidCallback onTap;
  final bool listMode;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = NoteColors.of(note.color, theme.brightness);
    final noteLabels = labels.where((l) => note.labelIds.contains(l.id)).toList();
    final title = note.title.trim().isEmpty ? 'Untitled' : note.title.trim();

    return Card(
      color: bg,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          label: 'Note $title',
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: listMode ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    NoteStatusIcons(note: note),
                  ],
                ),
                const SizedBox(height: 8),
                if (note.isLocked)
                  Row(children: [
                    Icon(Icons.lock, size: 16, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text('Protected content', style: theme.textTheme.bodySmall),
                  ])
                else if (note.content.trim().isNotEmpty)
                  listMode
                      ? Text(note.content.trim(),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: fontSize * 0.875))
                      : Expanded(
                          child: Text(note.content.trim(),
                              overflow: TextOverflow.fade,
                              style: TextStyle(fontSize: fontSize * 0.875)),
                        ),
                if (!listMode && (note.isLocked || note.content.trim().isEmpty)) const Spacer(),
                if (noteLabels.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final l in noteLabels.take(3))
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.colorScheme.outlineVariant),
                          ),
                          child: Text(l.name, style: theme.textTheme.labelSmall),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  note.isSharedWithMe
                      ? 'Shared by ${note.sharedByName ?? note.sharedByEmail ?? 'someone'}'
                      : DateFormat.yMMMd().add_Hm().format(note.updatedAt),
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
