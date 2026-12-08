import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

import '../../../../helpers/pump_page.dart';

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late MockRegisterCubit cubit;

  setUp(() {
    cubit = MockRegisterCubit();
    sl.registerFactory<RegisterCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  testWidgets('loading: Create account shows a progress indicator', (
    tester,
  ) async {
    when(() => cubit.state)
        .thenReturn(const RegisterState(status: RegisterStatus.loading));

    await pumpPage(tester, const RegisterPage());

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('invalid fields: each field shows its error (AC3)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const RegisterState(
        nameError: 'Name must be 2–40 characters',
        confirmPasswordError: "Passwords don't match",
      ),
    );

    await pumpPage(tester, const RegisterPage());

    expect(find.text('Name must be 2–40 characters'), findsOneWidget);
    expect(find.text("Passwords don't match"), findsOneWidget);
  });

  testWidgets('error: "This email is already used" in a snackbar (AC2)', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.value(
        const RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ),
      initialState: const RegisterState(status: RegisterStatus.loading),
    );

    await pumpPage(tester, const RegisterPage());
    await tester.pump();

    expect(find.text('This email is already used'), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
  });
}
