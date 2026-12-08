import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';

import '../../helpers.dart';
import '../../../../helpers/pump_page.dart';

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  late MockProfileCubit cubit;

  const ready = ProfileState(status: ProfileStatus.ready, user: tUser);

  setUp(() {
    cubit = MockProfileCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    sl.registerFactory<ProfileCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  testWidgets('loads the profile when opened', (tester) async {
    when(() => cubit.state).thenReturn(const ProfileState());

    await pumpPage(tester, const ProfilePage());

    verify(() => cubit.load()).called(1);
  });

  testWidgets('loading: shows a progress indicator', (tester) async {
    when(() => cubit.state)
        .thenReturn(const ProfileState(status: ProfileStatus.loading));

    await pumpPage(tester, const ProfilePage());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('error: shows the message and a retry button', (tester) async {
    when(() => cubit.state).thenReturn(
      const ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pumpPage(tester, const ProfilePage());
    await tester.tap(find.text('Try again'));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    verify(() => cubit.load()).called(2);
  });

  testWidgets('ready: shows name, read-only email and Sign out (AC10)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ready);

    await pumpPage(tester, const ProfilePage());

    expect(find.text('A'), findsOneWidget);
    expect(find.text('Amira Benali'), findsNWidgets(2));
    expect(find.text('amira@uni.edu'), findsNWidgets(2));
    expect(find.text("Email can't be changed"), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump();
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('saved: shows the "Name saved" snackbar (AC11)', (tester) async {
    whenListen(
      cubit,
      Stream.value(ready.copyWith(action: ProfileAction.saved)),
      initialState: ready,
    );

    await pumpPage(tester, const ProfilePage());
    await tester.pump();

    expect(find.text('Name saved'), findsOneWidget);
  });
}
