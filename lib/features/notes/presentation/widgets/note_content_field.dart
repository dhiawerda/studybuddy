import 'package:flutter/material.dart';

import '../../../../core/format/app_format.dart';
import '../../domain/validators/note_validators.dart';

/// "Content" label, a tall multiline field and a live "x / 20 000" counter
/// (AC9). Fills the space it is given.
class NoteContentField extends StatelessWidget {
  const NoteContentField({super.key, required this.controller, this.errorText});

  final TextEditingController controller;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Content', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Expanded(
          child: TextField(
            controller: controller,
            expands: true,
            maxLines: null,
            maxLength: NoteValidators.maxContentLength,
            textAlignVertical: TextAlignVertical.top,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'Write your notes here…',
              errorText: errorText,
              alignLabelWithHint: true,
            ),
            buildCounter:
                (_, {required currentLength, required isFocused, maxLength}) =>
                    Text(
                      '${AppFormat.count(currentLength)} / '
                      '${AppFormat.count(maxLength ?? 0)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
          ),
        ),
      ],
    );
  }
}
