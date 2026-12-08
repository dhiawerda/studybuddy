import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/load_error_view.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/study_hub_state.dart';
import '../cubit/summary_cubit.dart';
import '../widgets/flashcards_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/summary_tab.dart';

/// `/subjects/:subjectId/notes/:noteId/study`: note title + 3 tabs (AC1).
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<StudyHubCubit>()..load(subjectId: subjectId, noteId: noteId),
    child: _StudyHubView(subjectId: subjectId, noteId: noteId),
  );
}

class _StudyHubView extends StatelessWidget {
  const _StudyHubView({required this.subjectId, required this.noteId});

  final String subjectId;
  final String noteId;

  void _back(BuildContext context) => context.canPop()
      ? context.pop()
      : context.go(AppRouter.note(subjectId, noteId));

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<StudyHubCubit, StudyHubState>(
    listenWhen: (previous, current) =>
        current.status == StudyHubStatus.notFound,
    listener: (context, state) {
      showMessage(context, state.errorMessage ?? 'This note was deleted');
      context.go(AppRouter.subjectNotes(subjectId));
    },
    builder: (context, state) => switch (state) {
      StudyHubState(status: StudyHubStatus.ready, note: final Note note) =>
        _ReadyHub(
          note: note,
          canUseAi: state.canUseAi,
          onBack: () => _back(context),
        ),
      StudyHubState(status: StudyHubStatus.failure) => Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => _back(context))),
        body: LoadErrorView(
          message: state.errorMessage ?? 'Something went wrong.',
          onRetry: () => context.read<StudyHubCubit>().load(
            subjectId: subjectId,
            noteId: noteId,
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => _back(context))),
        body: const Center(child: CircularProgressIndicator()),
      ),
    },
  );
}

/// The three tool Cubits live here, above the tabs: switching tabs keeps
/// results; leaving the hub closes them (no emit after close, spec § 7).
class _ReadyHub extends StatelessWidget {
  const _ReadyHub({
    required this.note,
    required this.canUseAi,
    required this.onBack,
  });

  final Note note;
  final bool canUseAi;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => sl<SummaryCubit>()..show(note)),
      BlocProvider(create: (_) => sl<QuizCubit>()),
      BlocProvider(create: (_) => sl<FlashcardsCubit>()),
    ],
    child: DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: _HubAppBar(title: note.title, onBack: onBack),
        body: TabBarView(
          children: [
            SummaryTab(note: note, canUseAi: canUseAi),
            QuizTab(note: note, canUseAi: canUseAi),
            FlashcardsTab(note: note, canUseAi: canUseAi),
          ],
        ),
      ),
    ),
  );
}

/// "Study" + the note title, with the Summary / Quiz / Flashcards tabs.
class _HubAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _HubAppBar({required this.title, required this.onBack});

  static const double _toolbarHeight = 68;
  static const double _tabsHeight = 48;

  final String title;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight + _tabsHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBar(
      leading: BackButton(onPressed: onBack),
      titleSpacing: 0,
      toolbarHeight: _toolbarHeight,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Study',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge,
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_tabsHeight),
        child: ColoredBox(
          color: theme.colorScheme.surfaceContainerLow,
          child: const TabBar(
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 18),
                    SizedBox(width: 6),
                    Text('Summary'),
                  ],
                ),
              ),
              Tab(text: 'Quiz'),
              Tab(text: 'Flashcards'),
            ],
          ),
        ),
      ),
    );
  }
}
