import 'package:flutter/material.dart';

import '../../domain/entities/subject_palette.dart';

/// The 8 palette colors as round swatches; the selected one has a check.
class ColorSwatchPicker extends StatelessWidget {
  const ColorSwatchPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  static const _names = [
    'Indigo',
    'Teal',
    'Coral',
    'Amber',
    'Plum',
    'Sage',
    'Sky',
    'Rose',
  ];

  @override
  Widget build(BuildContext context) {
    final ring = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final (index, value) in SubjectPalette.colors.indexed)
          Semantics(
            selected: value == selected,
            button: true,
            label: _names[index],
            child: Tooltip(
              message: _names[index],
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => onSelected(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: value == selected ? ring : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(value),
                      shape: BoxShape.circle,
                    ),
                    child: value == selected
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
