import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_page.dart';
import 'package:studybuddy/features/subjects/presentation/widgets/color_swatch_picker.dart';

import '../../../../helpers/pump_page.dart';
import '../../helpers.dart';

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late MockSubjectsCubit cubit;

  setUp(() {
    cubit = MockSubjectsCubit();
    when(() => cubit.watch()).thenAnswer((_) async {});
    sl.registerFactory<SubjectsCubit>(() => cubit);
  });

  tearDown(() => sl.reset());

  testWidgets('starts the live list when opened', (tester) async {
    when(() => cubit.state).thenReturn(const SubjectsState());

    await pumpPage(tester, const SubjectsPage());

    verify(() => cubit.watch()).called(1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('empty: shows the Create your first subject button (AC1)', (
    tester,
  ) async {
    when(() => cubit.state)
        .thenReturn(const SubjectsState(status: SubjectsStatus.success));

    await pumpPage(tester, const SubjectsPage());

    expect(find.text('No subjects yet'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Create your first subject'),
      findsOneWidget,
    );
    expect(find.text('New subject'), findsOneWidget);
  });

  testWidgets('list: each tile shows its name and color (AC3)', (tester) async {
    when(() => cubit.state).thenReturn(
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [tSubject, tSubject2],
      ),
    );

    await pumpPage(tester, const SubjectsPage());

    expect(find.text('Algorithms'), findsOneWidget);
    expect(find.text('Databases'), findsOneWidget);
    final stripes = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.color)
        .whereType<Color>()
        .toList();
    expect(stripes, containsAll([Color(tIndigo), Color(tTeal)]));
    expect(find.byTooltip('Profile'), findsOneWidget);
  });

  testWidgets('error: shows the message and retries', (tester) async {
    when(() => cubit.state).thenReturn(
      const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await pumpPage(tester, const SubjectsPage());
    await tester.tap(find.text('Try again'));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    verify(() => cubit.watch()).called(2);
  });

  testWidgets('New subject opens the sheet with name and 8 colors (AC2)', (
    tester,
  ) async {
    when(() => cubit.state)
        .thenReturn(const SubjectsState(status: SubjectsStatus.success));
    when(
      () => cubit.create(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenAnswer((_) async {});

    await pumpPage(tester, const SubjectsPage());
    await tester.tap(find.text('New subject'));
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    expect(find.byType(ColorSwatchPicker), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Algorithms');
    await tester.tap(find.byTooltip('Teal'));
    await tester.pump();
    await tester.tap(find.text('Create subject'));

    verify(() => cubit.startForm()).called(1);
    verify(() => cubit.create(name: 'Algorithms', colorValue: tTeal)).called(1);
  });

  testWidgets('Delete asks "Delete <name> and its N notes?" (AC5)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      SubjectsState(status: SubjectsStatus.success, subjects: [tSubject]),
    );
    when(() => cubit.countNotes('sub-1')).thenAnswer((_) async => 3);
    when(() => cubit.delete('sub-1')).thenAnswer((_) async => true);

    await pumpPage(tester, const SubjectsPage());
    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Algorithms and its 3 notes?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    verify(() => cubit.delete('sub-1')).called(1);
  });

  testWidgets('cancelling the delete dialog deletes nothing', (tester) async {
    when(() => cubit.state).thenReturn(
      SubjectsState(status: SubjectsStatus.success, subjects: [tSubject]),
    );
    when(() => cubit.countNotes('sub-1')).thenAnswer((_) async => 1);

    await pumpPage(tester, const SubjectsPage());
    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Algorithms and its 1 note?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(() => cubit.delete(any()));
  });
}
