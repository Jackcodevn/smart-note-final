import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/debouncer.dart';
import '../../../data/models/label.dart';
import '../../../data/models/note.dart';
import '../../../data/models/user_preferences.dart';
import '../../../state/notes_controller.dart';
import '../../../state/prefs_controller.dart';
import '../../../state/providers.dart';
import '../../widgets/note_card.dart';
import '../../widgets/state_views.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _debouncer = Debouncer(const Duration(milliseconds: 300));

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(searchQueryProvider);
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {}); // update clear button
    _debouncer.run(() {
      if (mounted) ref.read(searchQueryProvider.notifier).state = value.trim();
    });
  }

  void _clearSearch() {
    _search.clear();
    _debouncer.cancel();
    ref.read(searchQueryProvider.notifier).state = '';
    setState(() {});
  }

  void _newNote() => context.push('/note/new');

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notesControllerProvider);
    final notes = ref.watch(visibleNotesProvider);
    final prefs = ref.watch(prefsControllerProvider);
    final query = ref.watch(searchQueryProvider);
    final selectedLabels = ref.watch(labelFilterProvider);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _newNote,
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true): _newNote,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () => _searchFocus.requestFocus(),
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () => _searchFocus.requestFocus(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('My notes'),
            actions: [
              if (state.syncing)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                ),
              PopupMenuButton<NoteSortBy>(
                tooltip: 'Sort notes',
                icon: const Icon(Icons.sort),
                initialValue: prefs.sortBy,
                onSelected: (v) => ref.read(prefsControllerProvider.notifier).update((p) => p.copyWith(sortBy: v)),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: NoteSortBy.updated, child: Text('Last modified')),
                  PopupMenuItem(value: NoteSortBy.created, child: Text('Date created')),
                ],
              ),
              IconButton(
                key: const Key('toggle-view'),
                tooltip: prefs.viewMode == NoteViewMode.grid ? 'Show as list' : 'Show as grid',
                icon: Icon(prefs.viewMode == NoteViewMode.grid ? Icons.view_agenda_outlined : Icons.grid_view),
                onPressed: () => ref.read(prefsControllerProvider.notifier).update((p) => p.copyWith(
                    viewMode: p.viewMode == NoteViewMode.grid ? NoteViewMode.list : NoteViewMode.grid)),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            tooltip: 'New note',
            onPressed: _newNote,
            icon: const Icon(Icons.add),
            label: const Text('New note'),
          ),
          body: RefreshIndicator(
            onRefresh: () => ref.read(notesControllerProvider.notifier).syncNow(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: TextField(
                      key: const Key('search-field'),
                      controller: _search,
                      focusNode: _searchFocus,
                      onChanged: _onSearchChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search notes (Ctrl+F)',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(tooltip: 'Clear search', icon: const Icon(Icons.close), onPressed: _clearSearch),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
                        isDense: true,
                      ),
                    ),
                  ),
                ),
                if (state.labels.isNotEmpty)
                  SliverToBoxAdapter(child: _LabelFilterBar(labels: state.labels, selected: selectedLabels)),
                ..._content(state, notes, prefs, query, selectedLabels),
                const SliverToBoxAdapter(child: SizedBox(height: 88)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(NotesState state, List<Note> notes, UserPreferences prefs, String query, Set<String> labels) {
    if (!state.ready) {
      return const [SliverFillRemaining(hasScrollBody: false, child: LoadingView(message: 'Loading notes…'))];
    }
    if (notes.isEmpty) {
      final filtering = query.isNotEmpty || labels.isNotEmpty;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: filtering
              ? const EmptyView(
                  icon: Icons.search_off,
                  title: 'No matching notes',
                  message: 'Try another keyword or clear the label filter.')
              : EmptyView(
                  icon: Icons.sticky_note_2_outlined,
                  title: 'No notes yet',
                  message: 'Create your first note – it is saved automatically.',
                  action: FilledButton.icon(onPressed: _newNote, icon: const Icon(Icons.add), label: const Text('New note')),
                ),
        ),
      ];
    }

    void open(Note n) => context.push('/note/${n.id}');

    if (prefs.viewMode == NoteViewMode.list) {
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          sliver: SliverList.separated(
            itemCount: notes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: NoteCard(
                  key: ValueKey(notes[i].id),
                  note: notes[i],
                  labels: state.labels,
                  listMode: true,
                  fontSize: prefs.noteFontSize,
                  onTap: () => open(notes[i]),
                ),
              ),
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: notes.length,
          itemBuilder: (context, i) => NoteCard(
            key: ValueKey(notes[i].id),
            note: notes[i],
            labels: state.labels,
            fontSize: prefs.noteFontSize,
            onTap: () => open(notes[i]),
          ),
        ),
      ),
    ];
  }
}

class _LabelFilterBar extends ConsumerWidget {
  const _LabelFilterBar({required this.labels, required this.selected});

  final List<Label> labels;
  final Set<String> selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          if (selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ActionChip(
                avatar: const Icon(Icons.clear, size: 16),
                label: const Text('Clear'),
                onPressed: () => ref.read(labelFilterProvider.notifier).state = const {},
              ),
            ),
          for (final l in labels)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilterChip(
                label: Text(l.name),
                selected: selected.contains(l.id),
                onSelected: (on) {
                  final next = {...selected};
                  on ? next.add(l.id) : next.remove(l.id);
                  ref.read(labelFilterProvider.notifier).state = next;
                },
              ),
            ),
        ],
      ),
    );
  }
}
