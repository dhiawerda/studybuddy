import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/auth_notice.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../widgets/app_logo.dart';
import '../widgets/auth_heading.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/footer_link.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../widgets/password_field.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../../core/widgets/submit_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => sl<LoginCubit>(), child: const _LoginView());
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _notice = sl<AuthNotice>();

  @override
  void initState() {
    super.initState();
    // A message may already be waiting, or arrive while this page is shown.
    _notice.addListener(_showNotice);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showNotice());
  }

  void _showNotice() {
    if (!mounted) return;
    final message = _notice.consume();
    if (message != null) showMessage(context, message);
  }

  @override
  void dispose() {
    _notice.removeListener(_showNotice);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => context.read<LoginCubit>().submit(
    email: _email.text,
    password: _password.text,
  );

  @override
  Widget build(BuildContext context) => BlocConsumer<LoginCubit, LoginState>(
    listenWhen: (previous, current) =>
        current.status == LoginStatus.failure && previous != current,
    listener: (context, state) =>
        showMessage(context, state.errorMessage ?? 'Something went wrong.'),
    builder: (context, state) => AuthScaffold(
      footer: FooterLink(
        text: "Don't have an account?",
        linkLabel: 'Create one',
        onTap: () => context.push(AppRouter.register),
      ),
      children: [
        const AppLogo(),
        const SizedBox(height: 48),
        const AuthHeading(
          title: 'Welcome back',
          subtitle: 'Sign in to continue',
        ),
        const SizedBox(height: 32),
        LabeledTextField(
          label: 'Email',
          controller: _email,
          icon: Icons.mail_outline,
          hint: 'you@university.edu',
          errorText: state.emailError,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),
        const SizedBox(height: 20),
        PasswordField(
          label: 'Password',
          controller: _password,
          hint: 'Enter your password',
          errorText: state.passwordError,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _submit(),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.push(AppRouter.forgotPassword),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: 8),
        SubmitButton(
          label: 'Sign in',
          loading: state.status == LoginStatus.loading,
          onPressed: _submit,
        ),
      ],
    ),
  );
}
