import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/subject_notes_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';
import 'auth_refresh_listenable.dart';

/// Route paths (docs/product/features.md § Screen map), auth redirect and
/// router factory. F3 replaces the study placeholder.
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

  static const _publicRoutes = {login, register, forgotPassword};

  /// Signed out → `/login` (except public auth pages).
  /// Signed in on `/login` or `/register` → `/subjects`.
  static String? redirect({
    required bool isSignedIn,
    required String location,
  }) {
    if (!isSignedIn) return _publicRoutes.contains(location) ? null : login;
    if (location == login || location == register) return subjects;
    return null;
  }

  static GoRouter createRouter({required AuthRefreshListenable auth}) =>
      GoRouter(
        initialLocation: subjects,
        refreshListenable: auth,
        redirect: (_, state) => redirect(
          isSignedIn: auth.isSignedIn,
          location: state.matchedLocation,
        ),
        routes: [
          GoRoute(path: login, builder: (_, _) => const LoginPage()),
          GoRoute(path: register, builder: (_, _) => const RegisterPage()),
          GoRoute(
            path: forgotPassword,
            builder: (_, _) => const ForgotPasswordPage(),
          ),
          GoRoute(path: profile, builder: (_, _) => const ProfilePage()),
          GoRoute(
            path: subjects,
            builder: (_, _) => const SubjectsPage(),
            routes: [
              GoRoute(
                path: ':subjectId',
                builder: (_, state) =>
                    SubjectNotesPage(subjectId: _subjectId(state)),
                routes: [
                  // Before ':noteId', so 'new' is not read as a note id.
                  GoRoute(
                    path: 'notes/new',
                    builder: (_, state) =>
                        NoteEditorPage(subjectId: _subjectId(state)),
                  ),
                  GoRoute(
                    path: 'notes/:noteId',
                    builder: (_, state) => NoteEditorPage(
                      subjectId: _subjectId(state),
                      noteId: state.pathParameters['noteId'],
                    ),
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

  static String _subjectId(GoRouterState state) =>
      state.pathParameters['subjectId']!;
}

/// Temporary screen until F3 builds the study hub.
class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: const Center(child: Text('Coming soon')),
  );
}
