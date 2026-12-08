import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/router/app_router.dart';

void main() {
  group('redirect when signed out (AC8)', () {
    String? redirect(String location) =>
        AppRouter.redirect(isSignedIn: false, location: location);

    test('protected routes go to /login', () {
      expect(redirect(AppRouter.subjects), AppRouter.login);
      expect(redirect(AppRouter.profile), AppRouter.login);
      expect(redirect(AppRouter.study('s1', 'n1')), AppRouter.login);
    });

    test('auth pages stay where they are', () {
      expect(redirect(AppRouter.login), isNull);
      expect(redirect(AppRouter.register), isNull);
      expect(redirect(AppRouter.forgotPassword), isNull);
    });
  });

  group('redirect when signed in (AC4, AC7)', () {
    String? redirect(String location) =>
        AppRouter.redirect(isSignedIn: true, location: location);

    test('/login and /register go to /subjects', () {
      expect(redirect(AppRouter.login), AppRouter.subjects);
      expect(redirect(AppRouter.register), AppRouter.subjects);
    });

    test('protected routes stay where they are', () {
      expect(redirect(AppRouter.subjects), isNull);
      expect(redirect(AppRouter.profile), isNull);
      expect(redirect(AppRouter.newNote('s1')), isNull);
    });
  });
}
