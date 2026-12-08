import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';

/// Root widget: theme + go_router.
class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'StudyBuddy',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    routerConfig: router,
  );
}
