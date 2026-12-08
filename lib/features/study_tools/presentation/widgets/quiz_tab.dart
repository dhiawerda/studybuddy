import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../notes/domain/entities/note.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'ai_error_view.dart';
import 'ai_generate_prompt.dart';
import 'ai_loading_view.dart';
import 'quiz_question_view.dart';
import 'quiz_result_view.dart';

/// Quiz tab (AC6–AC8).
class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note, required this.canUseAi});

  final Note note;
  final bool canUseAi;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizCubit>();
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) => switch (state.status) {
        QuizStatus.idle => AiGeneratePrompt(
          icon: Icons.quiz_outlined,
          title: 'Quiz',
          message: 'Test yourself with 5 multiple-choice questions.',
          buttonLabel: 'Generate quiz',
          enabled: canUseAi,
          onGenerate: () => cubit.generate(note),
        ),
        QuizStatus.loading => const AiLoadingView(
          message: 'Writing your quiz…',
        ),
        QuizStatus.failure => AiErrorView(
          message: state.errorMessage ?? "AI couldn't generate this.",
          onRetry: () => cubit.generate(note),
        ),
        QuizStatus.inProgress => QuizQuestionView(
          state: state,
          onAnswer: cubit.answer,
          onNext: cubit.next,
        ),
        QuizStatus.finished => QuizResultView(
          correct: state.correctCount,
          total: state.questions.length,
          canUseAi: canUseAi,
          onRetry: cubit.retrySameQuiz,
          onNewQuiz: () => cubit.generate(note),
        ),
      },
    );
  }
}
