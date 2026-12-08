import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

import '../../helpers.dart';

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockGetCurrentUser getCurrentUser;
  late MockUpdateDisplayName updateDisplayName;
  late MockSignOut signOut;

  const ready = ProfileState(status: ProfileStatus.ready, user: tUser);
  const renamed = AppUser(
    id: 'uid-1',
    email: 'amira@uni.edu',
    displayName: 'Amira B.',
  );

  setUp(() {
    getCurrentUser = MockGetCurrentUser();
    updateDisplayName = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  ProfileCubit build() =>
      ProfileCubit(getCurrentUser, updateDisplayName, signOut);

  group('load', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits [loading, ready] with the user (AC10)',
      setUp: () => when(() => getCurrentUser()).thenAnswer((_) async => tUser),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [ProfileState(status: ProfileStatus.loading), ready],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits [loading, failure] when the profile cannot be read',
      setUp: () =>
          when(() => getCurrentUser())
              .thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProfileState(status: ProfileStatus.loading),
        ProfileState(
          status: ProfileStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('save', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits [saving, saved] with the new name (AC11)',
      setUp: () =>
          when(() => updateDisplayName(any())).thenAnswer((_) async => renamed),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.save('Amira B.'),
      expect: () => [
        ready.copyWith(action: ProfileAction.saving),
        const ProfileState(
          status: ProfileStatus.ready,
          user: renamed,
          action: ProfileAction.saved,
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits [saving, failure] and keeps the old name on error',
      setUp: () =>
          when(() => updateDisplayName(any()))
              .thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.save('Amira B.'),
      expect: () => [
        ready.copyWith(action: ProfileAction.saving),
        ready.copyWith(
          action: ProfileAction.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'shows the name error and makes no call for a 1-character name',
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.save('A'),
      expect: () => [ready.copyWith(nameError: 'Name must be 2–40 characters')],
      verify: (_) => verifyNever(() => updateDisplayName(any())),
    );
  });

  group('signOut', () {
    blocTest<ProfileCubit, ProfileState>(
      'calls SignOut and emits signingOut (AC12)',
      setUp: () => when(() => signOut()).thenAnswer((_) async {}),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.signOut(),
      expect: () => [ready.copyWith(action: ProfileAction.signingOut)],
      verify: (_) => verify(() => signOut()).called(1),
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits failure when sign-out fails',
      setUp: () =>
          when(() => signOut())
              .thenThrow(const NetworkFailure('No connection. Try again.')),
      build: build,
      seed: () => ready,
      act: (cubit) => cubit.signOut(),
      expect: () => [
        ready.copyWith(action: ProfileAction.signingOut),
        ready.copyWith(
          action: ProfileAction.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });
}
