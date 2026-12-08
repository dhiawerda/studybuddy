import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/load_error_view.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../../core/widgets/submit_button.dart';
import '../../domain/validators/note_validators.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';
import '../widgets/note_content_field.dart';

/// `/subjects/:subjectId/notes/new` and `/subjects/:subjectId/notes/:noteId`
/// (AC9–AC13). [noteId] null = new note.
class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<NoteEditorCubit>()..load(subjectId: subjectId, noteId: noteId),
    child: _NoteEditorView(subjectId: subjectId, noteId: noteId),
  );
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _title = TextEditingController();
  final _content = TextEditingController();
  bool _filled = false;

  NoteEditorCubit get _cubit => context.read<NoteEditorCubit>();

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  /// Back to the subject's notes list.
  void _leave() => context.canPop()
      ? context.pop()
      : context.go(AppRouter.subjectNotes(widget.subjectId));

  /// Back button, close icon or system back: ask first when there are
  /// unsaved changes (AC11).
  Future<void> _onBack() async {
    final dirty = _cubit.hasChanges(title: _title.text, content: _content.text);
    if (dirty) {
      final discard = await showConfirmDialog(
        context,
        title: 'Discard changes?',
        message: 'Your edits to this note will be lost.',
        confirmLabel: 'Discard',
        destructive: true,
      );
      if (!discard || !mounted) return;
    }
    _leave();
  }

  Future<void> _onDelete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete this note?',
      message: "This can't be undone.",
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed && mounted) await _cubit.delete();
  }

  void _onState(BuildContext context, NoteEditorState state) {
    switch (state.status) {
      case NoteEditorStatus.ready when state.errorMessage != null:
        showMessage(context, state.errorMessage!);
      case NoteEditorStatus.ready when state.note != null && !_filled:
        // First load of an existing note: fill the fields once.
        _filled = true;
        _title.text = state.note!.title;
        _content.text = state.note!.content;
      case NoteEditorStatus.notFound:
        showMessage(context, state.errorMessage ?? 'This note was deleted');
        _leave();
      case NoteEditorStatus.saved || NoteEditorStatus.deleted:
        _leave();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<NoteEditorCubit, NoteEditorState>(
        listenWhen: (previous, current) => previous != current,
        listener: _onState,
        builder: (context, state) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onBack();
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: _onBack,
              ),
              title: Text(widget.noteId == null ? 'New note' : 'Edit note'),
              actions: [
                if (state.isEditing)
                  IconButton(
                    tooltip: 'Delete note',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: state.status == NoteEditorStatus.deleting
                        ? null
                        : _onDelete,
                  ),
                const SizedBox(width: 8),
              ],
            ),
            body: switch (state.status) {
              NoteEditorStatus.initial ||
              NoteEditorStatus.loading ||
              NoteEditorStatus.notFound => const Center(
                child: CircularProgressIndicator(),
              ),
              NoteEditorStatus.loadFailure => LoadErrorView(
                message: state.errorMessage ?? 'Something went wrong.',
                onRetry: () => _cubit.load(
                  subjectId: widget.subjectId,
                  noteId: widget.noteId,
                ),
              ),
              _ => _form(state),
            },
          ),
        ),
      );

  Widget _form(NoteEditorState state) {
    final noteId = widget.noteId;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledTextField(
              label: 'Title',
              controller: _title,
              hint: 'e.g. Graph traversal',
              maxLength: NoteValidators.maxTitleLength,
              errorText: state.titleError,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: NoteContentField(
                controller: _content,
                errorText: state.contentError,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (state.isEditing && noteId != null) ...[
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.push(AppRouter.study(widget.subjectId, noteId)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.secondary,
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Study'),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: SubmitButton(
                    label: 'Save',
                    loading: state.status == NoteEditorStatus.saving,
                    onPressed: () =>
                        _cubit.save(title: _title.text, content: _content.text),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
