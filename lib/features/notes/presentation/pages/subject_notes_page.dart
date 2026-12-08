import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/load_error_view.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../widgets/note_tile.dart';
import '../widgets/rename_subject_dialog.dart';

/// `/subjects/:subjectId`: the subject's notes, newest first (AC6–AC8),
/// with the subject's Rename / Delete menu (AC4, AC5).
class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({super.key, required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<NotesCubit>()..watch(subjectId),
    child: _SubjectNotesView(subjectId),
  );
}

enum _Menu { rename, delete }

class _SubjectNotesView extends StatelessWidget {
  const _SubjectNotesView(this.subjectId);

  final String subjectId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRouter.subjects);

  Future<void> _rename(BuildContext context, Subject subject) async {
    final name = await showRenameSubjectDialog(
      context,
      currentName: subject.name,
    );
    if (name != null && context.mounted) {
      await context.read<NotesCubit>().renameSubject(name);
    }
  }

  /// "Delete `name` and its N notes?" (AC5).
  Future<void> _delete(BuildContext context, Subject subject) async {
    final cubit = context.read<NotesCubit>();
    final count = await cubit.countNotes();
    if (count == null || !context.mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title:
          'Delete ${subject.name} and its $count '
          '${count == 1 ? 'note' : 'notes'}?',
      message: "This can't be undone.",
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed && await cubit.deleteSubject() && context.mounted) {
      context.go(AppRouter.subjects);
    }
  }

  void _onState(BuildContext context, NotesState state) {
    final message = state.actionMessage;
    if (message != null) showMessage(context, message);
    // Deleted here or on another device: back to the subjects list.
    if (state.subjectGone) context.go(AppRouter.subjects);
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<NotesCubit, NotesState>(
    listenWhen: (previous, current) =>
        (current.actionMessage != null &&
            previous.actionMessage != current.actionMessage) ||
        (current.subjectGone && !previous.subjectGone),
    listener: _onState,
    builder: (context, state) {
      final subject = state.subject;
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => _back(context)),
          titleSpacing: 0,
          title: _SubjectTitle(subject),
          actions: [
            if (subject != null)
              _SubjectMenu(
                onRename: () => _rename(context, subject),
                onDelete: () => _delete(context, subject),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(AppRouter.newNote(subjectId)),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('New note'),
        ),
        body: _NotesBody(subjectId: subjectId, state: state),
      );
    },
  );
}

/// Color dot + subject name (empty until the subject has loaded).
class _SubjectTitle extends StatelessWidget {
  const _SubjectTitle(this.subject);

  final Subject? subject;

  @override
  Widget build(BuildContext context) {
    final subject = this.subject;
    return Row(
      children: [
        if (subject != null)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: Color(subject.colorValue),
              shape: BoxShape.circle,
            ),
          ),
        Expanded(
          child: Text(
            subject?.name ?? '',
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ],
    );
  }
}

/// Rename / Delete subject (AC4, AC5).
class _SubjectMenu extends StatelessWidget {
  const _SubjectMenu({required this.onRename, required this.onDelete});

  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_Menu>(
    tooltip: 'Subject options',
    onSelected: (choice) => switch (choice) {
      _Menu.rename => onRename(),
      _Menu.delete => onDelete(),
    },
    itemBuilder: (_) => const [
      PopupMenuItem(value: _Menu.rename, child: Text('Rename subject')),
      PopupMenuItem(value: _Menu.delete, child: Text('Delete subject')),
    ],
  );
}

/// Loading · error + retry · empty · list (AC6, AC7).
class _NotesBody extends StatelessWidget {
  const _NotesBody({required this.subjectId, required this.state});

  final String subjectId;
  final NotesState state;

  @override
  Widget build(BuildContext context) => switch (state.status) {
    NotesStatus.failure => LoadErrorView(
      message: state.errorMessage ?? 'Something went wrong.',
      onRetry: () => context.read<NotesCubit>().watch(subjectId),
    ),
    NotesStatus.success when state.notes.isEmpty => EmptyStateView(
      icon: Icons.note_alt_outlined,
      title: 'No notes yet',
      message: 'Write your first note for this subject',
      actionLabel: 'New note',
      onAction: () => context.push(AppRouter.newNote(subjectId)),
    ),
    NotesStatus.success => ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: state.notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final note = state.notes[index];
        return NoteTile(
          note: note,
          onTap: () => context.push(AppRouter.note(subjectId, note.id)),
        );
      },
    ),
    _ => const Center(child: CircularProgressIndicator()),
  };
}
