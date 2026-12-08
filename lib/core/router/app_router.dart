import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import 'auth_refresh_listenable.dart';

/// Route paths (docs/product/features.md § Screen map), auth redirect and
/// router factory. F2 and F3 replace the remaining placeholders.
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
            builder: (_, _) =>
                const _Placeholder('Subjects', showProfile: true),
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

/// Temporary screen until F2 / F3 build the real one.
class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title, {this.showProfile = false});

  final String title;
  final bool showProfile;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        if (showProfile)
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push(AppRouter.profile),
          ),
      ],
    ),
    body: const Center(child: Text('Coming soon')),
  );
}
