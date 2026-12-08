import 'package:flutter/material.dart';

/// Soft amber notice (AC5). A notice, not an error: not the error color.
class StaleSummaryBanner extends StatelessWidget {
  const StaleSummaryBanner({super.key});

  static const Color _background = Color(0xFFFFF4DE);
  static const Color _border = Color(0xFFF0C873);
  static const Color _text = Color(0xFF7A4F00);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: _background,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, color: _text),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Your note changed since this summary',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: _text),
          ),
        ),
      ],
    ),
  );
}
