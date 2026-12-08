import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late GetCurrentUser getCurrentUser;

  setUp(() {
    repository = MockAuthRepository();
    getCurrentUser = GetCurrentUser(repository);
  });

  test('returns the profile of the signed-in user', () async {
    when(() => repository.currentUser()).thenAnswer((_) async => tUser);

    expect(await getCurrentUser(), tUser);
  });

  test('rethrows a NetworkFailure', () {
    when(() => repository.currentUser())
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => getCurrentUser(), throwsA(isA<NetworkFailure>()));
  });
}
