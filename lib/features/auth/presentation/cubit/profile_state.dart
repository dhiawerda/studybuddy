import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

/// Loading the profile.
enum ProfileStatus { initial, loading, ready, failure }

/// What happens after the profile is shown (save / sign out).
enum ProfileAction { idle, saving, saved, signingOut, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.action = ProfileAction.idle,
    this.nameError,
    this.errorMessage,
  });

  final ProfileStatus status;
  final AppUser? user;
  final ProfileAction action;
  final String? nameError;

  /// Shown as the load error, or in a snackbar when [action] is failure.
  final String? errorMessage;

  /// [nameError] and [errorMessage] are cleared unless passed again.
  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    ProfileAction? action,
    String? nameError,
    String? errorMessage,
  }) => ProfileState(
    status: status ?? this.status,
    user: user ?? this.user,
    action: action ?? this.action,
    nameError: nameError,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, user, action, nameError, errorMessage];
}
