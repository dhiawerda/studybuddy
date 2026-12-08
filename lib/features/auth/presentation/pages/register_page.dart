import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/auth_heading.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/footer_link.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import '../widgets/password_field.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../../core/widgets/submit_button.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<RegisterCubit>(),
    child: const _RegisterView(),
  );
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() => context.read<RegisterCubit>().submit(
    name: _name.text,
    email: _email.text,
    password: _password.text,
    confirmPassword: _confirm.text,
  );

  void _toLogin() =>
      context.canPop() ? context.pop() : context.go(AppRouter.login);

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<RegisterCubit, RegisterState>(
        listenWhen: (previous, current) =>
            current.status == RegisterStatus.failure && previous != current,
        listener: (context, state) =>
            showMessage(context, state.errorMessage ?? 'Something went wrong.'),
        builder: (context, state) => AuthScaffold(
          showBack: true,
          footer: FooterLink(
            text: 'Already have an account?',
            linkLabel: 'Sign in',
            onTap: _toLogin,
          ),
          children: [
            const SizedBox(height: 16),
            const AuthHeading(
              title: 'Create your account',
              subtitle: 'Start organizing your notes in minutes',
            ),
            const SizedBox(height: 32),
            ..._fields(state),
            const SizedBox(height: 28),
            SubmitButton(
              label: 'Create account',
              loading: state.status == RegisterStatus.loading,
              onPressed: _submit,
            ),
          ],
        ),
      );

  List<Widget> _fields(RegisterState state) => [
    LabeledTextField(
      label: 'Name',
      controller: _name,
      icon: Icons.person_outline,
      hint: 'Alex Rivera',
      helperText: '2–40 characters',
      errorText: state.nameError,
      autofillHints: const [AutofillHints.name],
    ),
    const SizedBox(height: 20),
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
      hint: 'Create a password',
      helperText: 'At least 8 characters',
      errorText: state.passwordError,
      autofillHints: const [AutofillHints.newPassword],
    ),
    const SizedBox(height: 20),
    PasswordField(
      label: 'Confirm password',
      controller: _confirm,
      hint: 'Repeat your password',
      errorText: state.confirmPasswordError,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _submit(),
    ),
  ];
}
