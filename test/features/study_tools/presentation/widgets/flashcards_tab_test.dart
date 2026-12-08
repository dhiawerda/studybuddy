import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/flashcards_tab.dart';

import '../../../../helpers/pump_page.dart';
import '../../helpers.dart';

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  setUpAll(() => registerFallbackValue(tLongNote));

  late FlashcardsCubit cubit;

  setUp(() {
    final generate = MockGenerateFlashcards();
    when(() => generate(any())).thenAnswer((_) async => tCards());
    cubit = FlashcardsCubit(generate);
  });

  tearDown(() => cubit.close());

  testWidgets('8 cards: flip on tap, counter moves with next (AC9, AC10)', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: FlashcardsTab(note: tLongNote, canUseAi: true),
        ),
      ),
    );
    await tester.tap(find.text('Generate flashcards'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 8'), findsOneWidget);
    expect(find.text('Term 1'), findsOneWidget);
    expect(find.text('Answer 1'), findsNothing);

    await tester.tap(find.text('Term 1'));
    await tester.pumpAndSettle();
    expect(find.text('Answer 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Next card'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 8'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('3 / 8'), findsOneWidget);
  });
}
