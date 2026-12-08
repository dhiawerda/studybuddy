import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

import '../../helpers.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;

  setUp(() => signIn = MockSignIn());

  void stubSignIn() => when(
    () => signIn(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => tUser);

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when credentials are correct',
    setUp: stubSignIn,
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'amira@uni.edu', password: 'secret123'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
    verify: (_) =>
        verify(() => signIn(email: 'amira@uni.edu', password: 'secret123'))
            .called(1),
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with "Wrong email or password"',
    setUp: () => when(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Wrong email or password')),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'amira@uni.edu', password: 'wrong123'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );

  blocTest<LoginCubit, LoginState>(
    'shows field errors and makes no sign-in call for invalid fields',
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.submit(email: 'amira', password: ''),
    expect: () => const [
      LoginState(
        emailError: 'Enter a valid email',
        passwordError: 'Password is required',
      ),
    ],
    verify: (_) => verifyNever(
      () => signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ),
  );
}
