import 'package:flutter/material.dart';

import '../../../subjects/domain/validators/subject_validators.dart';

/// Asks for a new subject name. Returns it, or null when cancelled.
/// The name is validated by the Cubit (RenameSubject use case).
Future<String?> showRenameSubjectDialog(
  BuildContext context, {
  required String currentName,
}) => showDialog<String>(
  context: context,
  builder: (_) => _RenameSubjectDialog(currentName),
);

class _RenameSubjectDialog extends StatefulWidget {
  const _RenameSubjectDialog(this.currentName);

  final String currentName;

  @override
  State<_RenameSubjectDialog> createState() => _RenameSubjectDialogState();
}

class _RenameSubjectDialogState extends State<_RenameSubjectDialog> {
  late final _name = TextEditingController(text: widget.currentName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_name.text);

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Rename subject'),
    content: TextField(
      controller: _name,
      autofocus: true,
      maxLength: SubjectValidators.maxNameLength,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(hintText: 'e.g. Algorithms'),
      onSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
