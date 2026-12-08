import 'package:flutter/material.dart';

import '../../domain/entities/app_user.dart';
import '../../../../core/widgets/labeled_text_field.dart';
import 'profile_header.dart';
import '../../../../core/widgets/submit_button.dart';

/// Profile content: header, editable name, read-only email, sign out.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.user,
    required this.onSave,
    required this.onSignOut,
    this.nameError,
    this.saving = false,
    this.signingOut = false,
  });

  final AppUser user;
  final ValueChanged<String> onSave;
  final VoidCallback onSignOut;
  final String? nameError;
  final bool saving;
  final bool signingOut;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final _name = TextEditingController(text: widget.user.displayName);
  late final _email = TextEditingController(text: widget.user.email);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ProfileHeader(user: widget.user),
        const SizedBox(height: 32),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Account', style: theme.textTheme.titleLarge),
                const SizedBox(height: 20),
                LabeledTextField(
                  label: 'Display name',
                  controller: _name,
                  icon: Icons.person_outline,
                  helperText: '2–40 characters',
                  errorText: widget.nameError,
                  textInputAction: TextInputAction.done,
                  onSubmitted: widget.onSave,
                ),
                const SizedBox(height: 20),
                LabeledTextField(
                  label: 'Email',
                  controller: _email,
                  icon: Icons.mail_outline,
                  readOnly: true,
                  helperText: "Email can't be changed",
                  suffix: const Icon(Icons.lock_outline),
                ),
                const SizedBox(height: 24),
                SubmitButton(
                  label: 'Save',
                  loading: widget.saving,
                  onPressed: () => widget.onSave(_name.text),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: widget.signingOut ? null : widget.onSignOut,
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
          ),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
