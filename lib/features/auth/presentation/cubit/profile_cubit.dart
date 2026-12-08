import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/update_display_name.dart';
import '../../domain/validators/auth_validators.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getCurrentUser, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final GetCurrentUser _getCurrentUser;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  Future<void> load() async {
    emit(const ProfileState(status: ProfileStatus.loading));
    try {
      final user = await _getCurrentUser();
      if (isClosed) return;
      if (user == null) {
        emit(
          const ProfileState(
            status: ProfileStatus.failure,
            errorMessage: 'You are signed out. Please sign in again.',
          ),
        );
        return;
      }
      emit(ProfileState(status: ProfileStatus.ready, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> save(String name) async {
    final nameError = AuthValidators.name(name);
    if (nameError != null) {
      emit(state.copyWith(action: ProfileAction.idle, nameError: nameError));
      return;
    }

    emit(state.copyWith(action: ProfileAction.saving));
    try {
      final user = await _updateDisplayName(name);
      if (isClosed) return;
      emit(state.copyWith(user: user, action: ProfileAction.saved));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          action: ProfileAction.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// The router sends the user to /login once the auth state changes.
  Future<void> signOut() async {
    emit(state.copyWith(action: ProfileAction.signingOut));
    try {
      await _signOut();
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          action: ProfileAction.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
