import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/labeled_text_field.dart';
import '../../../../core/widgets/submit_button.dart';
import '../../domain/entities/subject.dart';
import '../../domain/entities/subject_palette.dart';
import '../../domain/validators/subject_validators.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import 'color_swatch_picker.dart';

/// Opens the "New subject" sheet, or "Rename subject" when [subject] is set.
/// Needs a [SubjectsCubit] above [context].
Future<void> showSubjectFormSheet(BuildContext context, {Subject? subject}) {
  final cubit = context.read<SubjectsCubit>()..startForm();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: SubjectFormSheet(subject: subject),
    ),
  );
}

class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({super.key, this.subject});

  /// Null = create a new subject.
  final Subject? subject;

  @override
  State<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<SubjectFormSheet> {
  late final _name = TextEditingController(text: widget.subject?.name);
  int _color = SubjectPalette.colors.first;

  bool get _isRename => widget.subject != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<SubjectsCubit>();
    final subject = widget.subject;
    if (subject == null) {
      cubit.create(name: _name.text, colorValue: _color);
    } else {
      cubit.rename(id: subject.id, name: _name.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<SubjectsCubit, SubjectsState>(
      listenWhen: (previous, current) =>
          previous.formStatus != current.formStatus &&
          current.formStatus == SubjectFormStatus.saved,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, state) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isRename ? 'Rename subject' : 'New subject',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            LabeledTextField(
              label: 'Name',
              controller: _name,
              hint: 'e.g. Algorithms',
              maxLength: SubjectValidators.maxNameLength,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              errorText: state.nameError ?? state.actionMessage,
              onSubmitted: (_) => _submit(),
            ),
            if (!_isRename) ...[
              const SizedBox(height: 8),
              Text('Color', style: theme.textTheme.labelLarge),
              const SizedBox(height: 12),
              ColorSwatchPicker(
                selected: _color,
                onSelected: (value) => setState(() => _color = value),
              ),
            ],
            const SizedBox(height: 32),
            SubmitButton(
              label: _isRename ? 'Save' : 'Create subject',
              loading: state.formStatus == SubjectFormStatus.saving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
