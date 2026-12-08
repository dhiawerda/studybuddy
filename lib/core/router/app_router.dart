import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Route paths (docs/product/features.md § Screen map) and router factory.
///
/// Bootstrap version: every route shows a placeholder. Features replace the
/// placeholders with real pages, and F1 adds the auth `redirect`.
abstract final class AppRouter {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String profile = '/profile';

  static String subjectNotes(String subjectId) => '/subjects/$subjectId';
  static String newNote(String subjectId) => '/subjects/$subjectId/notes/new';
  static String note(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId';
  static String study(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId/study';

  static GoRouter createRouter() => GoRouter(
    initialLocation: login,
    routes: [
      GoRoute(path: login, builder: (_, _) => const _Placeholder('Login')),
      GoRoute(
        path: register,
        builder: (_, _) => const _Placeholder('Register'),
      ),
      GoRoute(
        path: forgotPassword,
        builder: (_, _) => const _Placeholder('Forgot password'),
      ),
      GoRoute(path: profile, builder: (_, _) => const _Placeholder('Profile')),
      GoRoute(
        path: subjects,
        builder: (_, _) => const _Placeholder('Subjects'),
        routes: [
          GoRoute(
            path: ':subjectId',
            builder: (_, _) => const _Placeholder('Subject notes'),
            routes: [
              GoRoute(
                path: 'notes/new',
                builder: (_, _) => const _Placeholder('New note'),
              ),
              GoRoute(
                path: 'notes/:noteId',
                builder: (_, _) => const _Placeholder('Edit note'),
                routes: [
                  GoRoute(
                    path: 'study',
                    builder: (_, _) => const _Placeholder('Study hub'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: const Center(child: Text('Coming soon')),
  );
}
