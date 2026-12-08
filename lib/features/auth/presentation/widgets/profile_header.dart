import 'package:flutter/material.dart';

import '../../domain/entities/app_user.dart';

/// Avatar with the name's initial, the display name and the email.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user});

  final AppUser user;

  String get _initial {
    final name = user.displayName.trim();
    return name.isEmpty ? '?' : name.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: colors.primary,
          child: Text(
            _initial,
            style: theme.textTheme.headlineLarge?.copyWith(
              color: colors.inversePrimary,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          user.displayName,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          user.email,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
