import 'package:flutter/material.dart';

import '../../domain/entities/subject.dart';

enum _SubjectMenu { rename, delete }

/// A subject card: color stripe, name and a Rename / Delete menu (AC3–AC5).
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: Color(subject.colorValue)),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    subject.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              PopupMenuButton<_SubjectMenu>(
                tooltip: 'Subject options',
                icon: const Icon(Icons.more_vert),
                onSelected: (choice) => switch (choice) {
                  _SubjectMenu.rename => onRename(),
                  _SubjectMenu.delete => onDelete(),
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _SubjectMenu.rename,
                    child: Text('Rename'),
                  ),
                  PopupMenuItem(
                    value: _SubjectMenu.delete,
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
