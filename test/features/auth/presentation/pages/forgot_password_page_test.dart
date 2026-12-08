import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_page.dart';

import '../../../../helpers/pump_page.dart';

class MockForgotPasswordCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

void main() {
  late MockForgotPasswordCubit cubit;

  setUp(() {
    cubit = MockForgotPasswordCubit();
    sl.registerFactory<ForgotPasswordCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  const sentMessage = 'If an account exists, a reset email was sent';

  testWidgets('idle: form without the sent message', (tester) async {
    when(() => cubit.state).thenReturn(const ForgotPasswordState());

    await pumpPage(tester, const ForgotPasswordPage());

    expect(find.text('Reset your password'), findsOneWidget);
    expect(find.text('Send link'), findsOneWidget);
    expect(find.text(sentMessage), findsNothing);
  });

  testWidgets('loading: Send link shows a progress indicator', (tester) async {
    when(() => cubit.state).thenReturn(
      const ForgotPasswordState(status: ForgotPasswordStatus.loading),
    );

    await pumpPage(tester, const ForgotPasswordPage());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('sent: shows the neutral confirmation (AC9)', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const ForgotPasswordState(status: ForgotPasswordStatus.sent));

    await pumpPage(tester, const ForgotPasswordPage());

    expect(find.text(sentMessage), findsOneWidget);
  });

  testWidgets('error: shows the failure in a snackbar', (tester) async {
    whenListen(
      cubit,
      Stream.value(
        const ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ),
      initialState: const ForgotPasswordState(),
    );

    await pumpPage(tester, const ForgotPasswordPage());
    await tester.pump();

    expect(find.text('No connection. Try again.'), findsOneWidget);
  });
}
