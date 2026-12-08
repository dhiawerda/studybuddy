import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studybuddy/core/theme/app_theme.dart';

/// Pumps [page] at [location] inside a small GoRouter whose parent route
/// `/subjects/:subjectId` shows the text "Notes list", so tests can check
/// that the page navigated back.
Future<void> pumpRouterPage(
  WidgetTester tester, {
  required String location,
  required Widget page,
}) async {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/subjects',
        builder: (_, _) => const Scaffold(body: Text('Subjects list')),
        routes: [
          GoRoute(
            path: ':subjectId',
            builder: (_, _) => const Scaffold(body: Text('Notes list')),
            routes: [
              GoRoute(path: 'notes/new', builder: (_, _) => page),
              GoRoute(path: 'notes/:noteId', builder: (_, _) => page),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
  );
  await tester.pump();
}
