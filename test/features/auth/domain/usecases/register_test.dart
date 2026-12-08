import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late Register register;

  setUp(() {
    repository = MockAuthRepository();
    register = Register(repository);
  });

  When<Future<AppUser>> stubRegister() => when(
    () => repository.register(
      name: any(named: 'name'),
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  test('registers with a trimmed name and normalized email', () async {
    stubRegister().thenAnswer((_) async => tUser);

    final user = await register(
      name: '  Amira Benali ',
      email: ' Amira@Uni.EDU',
      password: 'secret123',
    );

    expect(user, tUser);
    verify(
      () => repository.register(
        name: 'Amira Benali',
        email: 'amira@uni.edu',
        password: 'secret123',
      ),
    ).called(1);
  });

  test('rethrows "This email is already used"', () {
    stubRegister().thenThrow(const AuthFailure('This email is already used'));

    expect(
      () => register(name: 'Amira', email: 'a@uni.edu', password: 'secret123'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          'This email is already used',
        ),
      ),
    );
  });

  test('throws ValidationFailure for a short password, no network call', () {
    expect(
      () => register(name: 'Amira', email: 'a@uni.edu', password: 'short'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
