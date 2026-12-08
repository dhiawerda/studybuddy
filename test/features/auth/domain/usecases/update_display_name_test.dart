import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName updateDisplayName;

  setUp(() {
    repository = MockAuthRepository();
    updateDisplayName = UpdateDisplayName(repository);
  });

  test('saves the trimmed name and returns the updated user', () async {
    when(() => repository.updateDisplayName(any()))
        .thenAnswer((_) async => tUser);

    final user = await updateDisplayName('  Amira Benali  ');

    expect(user, tUser);
    verify(() => repository.updateDisplayName('Amira Benali')).called(1);
  });

  test('rethrows a NetworkFailure', () {
    when(() => repository.updateDisplayName(any()))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => updateDisplayName('Amira'), throwsA(isA<NetworkFailure>()));
  });

  test('throws ValidationFailure for a 1-character name', () {
    expect(() => updateDisplayName('A'), throwsA(isA<ValidationFailure>()));
    verifyNever(() => repository.updateDisplayName(any()));
  });
}
