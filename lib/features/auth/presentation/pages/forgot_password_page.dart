import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/forgot_password_cubit.dart';
import '../cubit/forgot_password_state.dart';
import '../widgets/auth_heading.dart';
import '../widgets/auth_scaffold.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../widgets/reset_sent_card.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../../core/widgets/submit_button.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ForgotPasswordCubit>(),
    child: const _ForgotPasswordView(),
  );
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() => context.read<ForgotPasswordCubit>().submit(_email.text);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (previous, current) =>
          current.status == ForgotPasswordStatus.failure && previous != current,
      listener: (context, state) =>
          showMessage(context, state.errorMessage ?? 'Something went wrong.'),
      builder: (context, state) => AuthScaffold(
        showBack: true,
        footer: Center(
          child: TextButton(
            onPressed: () => context.go(AppRouter.login),
            child: const Text('Back to sign in'),
          ),
        ),
        children: [
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: CircleAvatar(
              radius: 28,
              backgroundColor: colors.primaryContainer,
              child: Icon(Icons.lock_reset, color: colors.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: 28),
          const AuthHeading(
            title: 'Reset your password',
            subtitle:
                "Enter your email and we'll send you a link to choose a new "
                'password.',
          ),
          const SizedBox(height: 32),
          LabeledTextField(
            label: 'Email',
            controller: _email,
            icon: Icons.mail_outline,
            hint: 'you@university.edu',
            errorText: state.emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          SubmitButton(
            label: 'Send link',
            loading: state.status == ForgotPasswordStatus.loading,
            onPressed: _submit,
          ),
          if (state.status == ForgotPasswordStatus.sent) ...[
            const SizedBox(height: 24),
            const ResetSentCard(),
          ],
        ],
      ),
    );
  }
}
