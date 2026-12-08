import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late MockSendPasswordReset sendPasswordReset;

  setUp(() => sendPasswordReset = MockSendPasswordReset());

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, sent] when the reset email is requested',
    setUp: () => when(() => sendPasswordReset(any())).thenAnswer((_) async {}),
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.submit('amira@uni.edu'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(status: ForgotPasswordStatus.sent),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] when there is no connection',
    setUp: () =>
        when(() => sendPasswordReset(any()))
            .thenThrow(const NetworkFailure('No connection. Try again.')),
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.submit('amira@uni.edu'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(
        status: ForgotPasswordStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'shows the email error and makes no call for an invalid email',
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.submit(''),
    expect: () => const [ForgotPasswordState(emailError: 'Email is required')],
    verify: (_) => verifyNever(() => sendPasswordReset(any())),
  );
}
