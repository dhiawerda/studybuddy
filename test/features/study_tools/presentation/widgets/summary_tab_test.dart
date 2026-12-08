import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/summary_tab.dart';

import '../../../../helpers/pump_page.dart';
import '../../helpers.dart';

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late MockSummaryCubit cubit;

  setUp(() => cubit = MockSummaryCubit());

  Future<void> pump(WidgetTester tester, {bool canUseAi = true}) => pumpPage(
    tester,
    Scaffold(
      body: BlocProvider<SummaryCubit>.value(
        value: cubit,
        child: SummaryTab(note: tLongNote, canUseAi: canUseAi),
      ),
    ),
  );

  testWidgets('short note: hint and disabled Generate (AC2)', (tester) async {
    when(() => cubit.state).thenReturn(const SummaryState());

    await pump(tester, canUseAi: false);

    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
    await tester.tap(find.text('Generate summary'));
    verifyNever(() => cubit.generate(any()));
  });

  testWidgets('loading state (AC3)', (tester) async {
    when(() => cubit.state)
        .thenReturn(const SummaryState(status: SummaryStatus.loading));

    await pump(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Writing your summary…'), findsOneWidget);
  });

  testWidgets('saved summary: bullets, date and Regenerate (AC4)', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      SummaryState(
        status: SummaryStatus.success,
        summary: '• One\n• Two\n• Three',
        generatedAt: DateTime(2026, 12, 8),
      ),
    );
    when(() => cubit.generate(any())).thenAnswer((_) async {});

    await pump(tester);

    expect(find.text('One'), findsOneWidget);
    expect(find.text('Three'), findsOneWidget);
    expect(find.text('Generated 8 Dec 2026'), findsOneWidget);
    expect(find.text('Your note changed since this summary'), findsNothing);
    await tester.tap(find.text('Regenerate'));
    verify(() => cubit.generate(tLongNote)).called(1);
  });

  testWidgets('stale summary shows the amber banner (AC5)', (tester) async {
    when(() => cubit.state).thenReturn(
      const SummaryState(
        status: SummaryStatus.success,
        summary: '• One\n• Two\n• Three',
        isStale: true,
      ),
    );

    await pump(tester);

    expect(find.text('Your note changed since this summary'), findsOneWidget);
  });

  testWidgets('failure: message and Retry (AC11)', (tester) async {
    when(() => cubit.state).thenReturn(
      const SummaryState(
        status: SummaryStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    );
    when(() => cubit.generate(any())).thenAnswer((_) async {});

    await pump(tester);
    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    await tester.tap(find.text('Retry'));

    verify(() => cubit.generate(tLongNote)).called(1);
  });
}
