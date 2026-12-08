import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/load_error_view.dart';
import '../../../../core/widgets/show_message.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import '../widgets/delete_subject_flow.dart';
import '../widgets/subject_form_sheet.dart';
import '../widgets/subject_tile.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<SubjectsCubit>()..watch(),
    child: const _SubjectsView(),
  );
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Text('My subjects', style: theme.textTheme.headlineSmall),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined, size: 28),
            onPressed: () => context.push(AppRouter.profile),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showSubjectFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
      body: BlocConsumer<SubjectsCubit, SubjectsState>(
        // A failure inside the open sheet is shown in the sheet itself.
        listenWhen: (previous, current) =>
            current.actionMessage != null &&
            previous.actionMessage != current.actionMessage &&
            (ModalRoute.of(context)?.isCurrent ?? true),
        listener: (context, state) =>
            showMessage(context, state.actionMessage!),
        builder: (context, state) => switch (state.status) {
          SubjectsStatus.failure => LoadErrorView(
            message: state.errorMessage ?? 'Something went wrong.',
            onRetry: context.read<SubjectsCubit>().watch,
          ),
          SubjectsStatus.success when state.subjects.isEmpty => EmptyStateView(
            icon: Icons.auto_stories_outlined,
            title: 'No subjects yet',
            message: 'Create a subject to start organizing your notes',
            actionLabel: 'Create your first subject',
            onAction: () => showSubjectFormSheet(context),
          ),
          SubjectsStatus.success => ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: state.subjects.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final subject = state.subjects[index];
              return SubjectTile(
                subject: subject,
                onTap: () => context.push(AppRouter.subjectNotes(subject.id)),
                onRename: () => showSubjectFormSheet(context, subject: subject),
                onDelete: () => confirmDeleteSubject(context, subject),
              );
            },
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
