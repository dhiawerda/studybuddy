import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';

void main() {
  const model = AppUserModel(
    id: 'uid-1',
    email: 'amira@uni.edu',
    displayName: 'Amira Benali',
  );

  test('toMap writes displayName and email (users/{uid} fields)', () {
    expect(model.toMap(), {
      'displayName': 'Amira Benali',
      'email': 'amira@uni.edu',
    });
  });

  test('fromMap reads a users/{uid} document', () {
    final parsed = AppUserModel.fromMap('uid-1', {
      'displayName': 'Amira Benali',
      'email': 'amira@uni.edu',
      'createdAt': DateTime(2026),
    });

    expect(parsed.toEntity(), model.toEntity());
  });

  test('fromMap falls back to empty strings for missing fields', () {
    final parsed = AppUserModel.fromMap('uid-1', const {});

    expect(
      parsed.toEntity(),
      const AppUser(id: 'uid-1', email: '', displayName: ''),
    );
  });
}
