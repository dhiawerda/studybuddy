import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const tUser = AppUser(
  id: 'uid-1',
  email: 'amira@uni.edu',
  displayName: 'Amira Benali',
);
