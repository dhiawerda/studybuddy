import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_notice.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

import '../../helpers.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister register;
  late AuthNotice notice;

  setUp(() {
    register = MockRegister();
    notice = AuthNotice();
  });

  tearDown(() => notice.dispose());

  RegisterCubit build() => RegisterCubit(register, notice);

  Future<void> submitValid(RegisterCubit cubit) => cubit.submit(
    name: 'Amira Benali',
    email: 'amira@uni.edu',
    password: 'secret123',
    confirmPassword: 'secret123',
  );

  When<Future<AppUser>> whenRegister() => when(
    () => register(
      name: any(named: 'name'),
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when the account is created',
    setUp: () => whenRegister().thenAnswer((_) async => tUser),
    build: build,
    act: submitValid,
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] with "This email is already used"',
    setUp: () => whenRegister().thenThrow(
      const AuthFailure('This email is already used'),
    ),
    build: build,
    act: submitValid,
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'This email is already used',
      ),
    ],
    verify: (_) => expect(notice.value, isNull),
  );

  blocTest<RegisterCubit, RegisterState>(
    'shows every field error and makes no network call (AC3)',
    build: build,
    act: (cubit) => cubit.submit(
      name: 'A',
      email: 'amira',
      password: 'short',
      confirmPassword: 'different',
    ),
    expect: () => const [
      RegisterState(
        nameError: 'Name must be 2–40 characters',
        emailError: 'Enter a valid email',
        passwordError: 'Password must be at least 8 characters',
        confirmPasswordError: "Passwords don't match",
      ),
    ],
    verify: (_) => verifyNever(
      () => register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ),
  );

  group('profile write fails twice after the router left /register (§ 7)', () {
    const message = "We couldn't create your profile. Please try again.";
    late Completer<AppUser> pending;

    blocTest<RegisterCubit, RegisterState>(
      'hands the error to AuthNotice and does not emit after close',
      setUp: () {
        pending = Completer<AppUser>();
        whenRegister().thenAnswer((_) => pending.future);
      },
      build: build,
      act: (cubit) async {
        final submitting = submitValid(cubit);
        await cubit.close(); // the router replaced the Register page
        pending.completeError(const AuthFailure(message));
        await submitting;
      },
      expect: () => const [RegisterState(status: RegisterStatus.loading)],
      verify: (_) => expect(notice.value, message),
    );
  });
}
