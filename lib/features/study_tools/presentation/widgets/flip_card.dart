import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/flashcard.dart';

/// Tap to flip between the front (question / term) and the back (answer)
/// (AC10). Which side shows is purely visual state, so it lives here.
class FlipCard extends StatefulWidget {
  const FlipCard({super.key, required this.card});

  final Flashcard card;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard> {
  bool _showBack = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: _showBack ? 'Answer. Tap to flip back' : 'Question. Tap to flip',
    child: GestureDetector(
      onTap: () => setState(() => _showBack = !_showBack),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _showBack ? math.pi : 0),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        builder: (context, angle, _) {
          final backVisible = angle > math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: backVisible
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: _Face(
                      label: 'Answer',
                      text: widget.card.back,
                      isBack: true,
                    ),
                  )
                : _Face(
                    label: 'Question',
                    text: widget.card.front,
                    isBack: false,
                  ),
          );
        },
      ),
    ),
  );
}

class _Face extends StatelessWidget {
  const _Face({required this.label, required this.text, required this.isBack});

  final String label;
  final String text;
  final bool isBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Chip(
              label: Text(label),
              backgroundColor: isBack
                  ? colors.secondaryContainer
                  : colors.primaryContainer,
              side: BorderSide.none,
              shape: const StadiumBorder(),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: isBack
                      ? theme.textTheme.titleLarge?.copyWith(
                          fontFamily: theme.textTheme.bodyLarge?.fontFamily,
                          fontWeight: FontWeight.w500,
                        )
                      : theme.textTheme.headlineSmall,
                ),
              ),
            ),
          ),
          _FlipHint(isBack: isBack),
        ],
      ),
    );
  }
}

class _FlipHint extends StatelessWidget {
  const _FlipHint({required this.isBack});

  final bool isBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.outline;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.touch_app_outlined, size: 18, color: outline),
        const SizedBox(width: 6),
        Text(
          isBack ? 'Tap to see the question' : 'Tap to flip',
          style: theme.textTheme.labelMedium?.copyWith(color: outline),
        ),
      ],
    );
  }
}
