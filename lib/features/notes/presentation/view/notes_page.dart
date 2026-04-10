import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_data_sync_module_project/features/notes/domain/models/note.dart';
import 'package:offline_data_sync_module_project/features/notes/presentation/bloc/notes_bloc.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double keyboardInset = MediaQuery.of(context).viewInsets.bottom;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Sync Notes'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Sync now',
            onPressed: () => context.read<NotesBloc>().add(const SyncTriggered()),
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: BlocBuilder<NotesBloc, NotesState>(
        builder: (BuildContext context, NotesState state) {
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Theme.of(context).colorScheme.primaryContainer.withAlpha(65),
                  Theme.of(context).colorScheme.surface,
                ],
              ),
            ),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    children: <Widget>[
                      _StatusHero(state: state),
                      const SizedBox(height: 12),
                      _QuickActions(state: state),
                    ],
                  ),
                ),
                Expanded(
                  child: state.notes.isEmpty
                      ? _EmptyState(onAddTap: () => _controller.clear())
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          itemCount: state.notes.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (BuildContext context, int index) {
                            final Note note = state.notes[index];
                            return _NoteCard(note: note);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addNote(context),
                    decoration: InputDecoration(
                      hintText: 'Add a note...',
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(56, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => _addNote(context),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _addNote(BuildContext context) {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<NotesBloc>().add(NoteAdded(text));
    _controller.clear();
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.state});

  final NotesState state;

  @override
  Widget build(BuildContext context) {
    final Color onlineColor = state.online ? Colors.green : Colors.orange;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(state.online ? Icons.wifi : Icons.wifi_off, color: onlineColor),
                const SizedBox(width: 8),
                Text(
                  state.online ? 'Online' : 'Offline',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                Text(
                  'Pending: ${state.pendingQueueSize}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _MetricPill(
                  icon: Icons.check_circle_outline,
                  label: 'Success',
                  value: state.syncSuccessCount.toString(),
                  color: Colors.green,
                ),
                _MetricPill(
                  icon: Icons.error_outline,
                  label: 'Fail',
                  value: state.syncFailCount.toString(),
                  color: Colors.redAccent,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.state});

  final NotesState state;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        _ActionButton(
          icon: state.online ? Icons.wifi_off : Icons.wifi,
          label: state.online ? 'Go Offline' : 'Go Online',
          onPressed: () => context.read<NotesBloc>().add(NetworkToggled(!state.online)),
        ),
        _ActionButton(
          icon: Icons.sync,
          label: 'Sync Now',
          onPressed: () => context.read<NotesBloc>().add(const SyncTriggered()),
        ),
        _ActionButton(
          icon: Icons.refresh,
          label: 'Refresh',
          onPressed: () => context.read<NotesBloc>().add(const NotesRefreshed()),
        ),
        _ActionButton(
          icon: Icons.warning_amber_rounded,
          label: 'Fail Once',
          onPressed: () => context.read<NotesBloc>().add(
            const FailureSimulationRequested(),
          ),
        ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    note.text,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Updated ${note.updatedAt.toLocal()}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _NoteActions(note: note),
          ],
        ),
      ),
    );
  }
}

class _NoteActions extends StatelessWidget {
  const _NoteActions({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        IconButton.filledTonal(
          tooltip: 'Save',
          onPressed: () => context.read<NotesBloc>().add(NoteSavedToggled(note)),
          icon: Icon(note.isSaved ? Icons.bookmark : Icons.bookmark_border),
        ),
        const SizedBox(height: 6),
        IconButton.filledTonal(
          tooltip: 'Like',
          onPressed: () => context.read<NotesBloc>().add(NoteLikedToggled(note)),
          icon: Icon(note.isLiked ? Icons.favorite : Icons.favorite_border),
        ),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Text('$label: $value'),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAddTap});

  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.sticky_note_2_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'No notes yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Use the input bar below to create your first note.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
