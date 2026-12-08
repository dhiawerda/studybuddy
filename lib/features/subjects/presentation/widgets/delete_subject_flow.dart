import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/subject.dart';
import '../cubit/subjects_cubit.dart';

/// Counts the notes, asks "Delete `name` and its N notes?" (AC5) and
/// deletes when confirmed. Returns true when the delete was started.
/// Needs a [SubjectsCubit] above [context].
Future<bool> confirmDeleteSubject(BuildContext context, Subject subject) async {
  final cubit = context.read<SubjectsCubit>();
  final count = await cubit.countNotes(subject.id);
  if (count == null || !context.mounted) return false;
  final confirmed = await showConfirmDialog(
    context,
    title:
        'Delete ${subject.name} and its $count '
        '${count == 1 ? 'note' : 'notes'}?',
    message: "This can't be undone.",
    confirmLabel: 'Delete',
    destructive: true,
  );
  if (!confirmed) return false;
  return cubit.delete(subject.id);
}
