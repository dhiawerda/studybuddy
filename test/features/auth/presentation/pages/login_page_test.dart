import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_notice.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';

import '../../../../helpers/pump_page.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockLoginCubit cubit;
  late AuthNotice notice;

  setUp(() {
    cubit = MockLoginCubit();
    notice = AuthNotice();
    sl
      ..registerFactory<LoginCubit>(() => cubit)
      ..registerSingleton<AuthNotice>(notice);
  });

  tearDown(() => sl.reset());

  group('sign-up error handed over from Register (spec § 7)', () {
    const message = "We couldn't create your profile. Please try again.";

    testWidgets('shows a message that was waiting before Login opened', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(const LoginState());
      notice.post(message);

      await pumpPage(tester, const LoginPage());
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
      expect(notice.value, isNull, reason: 'shown once, then cleared');
    });

    testWidgets('shows a message that arrives while Login is open', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(const LoginState());
      await pumpPage(tester, const LoginPage());
      await tester.pump();
      expect(find.byType(SnackBar), findsNothing);

      notice.post(message);
      await tester.pump();

      expect(find.text(message), findsOneWidget);
    });
  });

  testWidgets('shows the Stitch form in the initial state', (tester) async {
    when(() => cubit.state).thenReturn(const LoginState());

    await pumpPage(tester, const LoginPage());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create one'), findsOneWidget);
  });

  testWidgets('loading: button shows a progress indicator and is disabled '
      '(AC6)', (tester) async {
    when(() => cubit.state)
        .thenReturn(const LoginState(status: LoginStatus.loading));

    await pumpPage(tester, const LoginPage());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('error: shows "Wrong email or password" in a snackbar (AC5)', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.value(
        const LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ),
      initialState: const LoginState(status: LoginStatus.loading),
    );

    await pumpPage(tester, const LoginPage());
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('Wrong email or password'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows field errors under the fields', (tester) async {
    when(() => cubit.state).thenReturn(
      const LoginState(
        emailError: 'Enter a valid email',
        passwordError: 'Password is required',
      ),
    );

    await pumpPage(tester, const LoginPage());

    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}
