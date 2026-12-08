import 'package:flutter/material.dart';

/// Stitch-style field: a label above an outlined field with a leading icon.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    this.hint,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.readOnly = false,
    this.suffix,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool obscureText;
  final bool readOnly;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onSubmitted: onSubmitted,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: readOnly ? theme.colorScheme.onSurfaceVariant : null,
          ),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            errorText: errorText,
            prefixIcon: Icon(icon),
            suffixIcon: suffix,
            fillColor: readOnly ? theme.colorScheme.surfaceContainer : null,
          ),
        ),
      ],
    );
  }
}
