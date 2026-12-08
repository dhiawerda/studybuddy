import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late WatchAuthState watchAuthState;

  setUp(() {
    repository = MockAuthRepository();
    watchAuthState = WatchAuthState(repository);
  });

  test('emits the signed-in user then null after sign-out', () {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.fromIterable([tUser, null]));

    expect(watchAuthState(), emitsInOrder([tUser, null]));
  });

  test('forwards a Failure from the stream', () {
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.error(const AuthFailure('Session expired')));

    expect(watchAuthState(), emitsError(isA<AuthFailure>()));
  });
}
