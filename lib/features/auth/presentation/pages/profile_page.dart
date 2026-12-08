import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../../../../core/widgets/load_error_view.dart';
import '../widgets/profile_form.dart';
import '../../../../core/widgets/show_message.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ProfileCubit>()..load(),
    child: const _ProfileView(),
  );
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  void _onAction(BuildContext context, ProfileState state) {
    switch (state.action) {
      case ProfileAction.saved:
        showMessage(context, 'Name saved');
      case ProfileAction.failure:
        showMessage(context, state.errorMessage ?? 'Something went wrong.');
      case ProfileAction.idle ||
          ProfileAction.saving ||
          ProfileAction.signingOut:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Profile'),
      leading: BackButton(
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(AppRouter.subjects),
      ),
    ),
    body: BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) => previous.action != current.action,
      listener: _onAction,
      builder: (context, state) {
        final cubit = context.read<ProfileCubit>();
        final user = state.user;
        return switch (state.status) {
          ProfileStatus.failure => LoadErrorView(
            message: state.errorMessage ?? 'Something went wrong.',
            onRetry: cubit.load,
          ),
          ProfileStatus.ready when user != null => ProfileForm(
            user: user,
            nameError: state.nameError,
            saving: state.action == ProfileAction.saving,
            signingOut: state.action == ProfileAction.signingOut,
            onSave: cubit.save,
            onSignOut: cubit.signOut,
          ),
          _ => const Center(child: CircularProgressIndicator()),
        };
      },
    ),
  );
}
