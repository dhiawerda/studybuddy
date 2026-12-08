import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/send_password_reset.dart';
import '../../domain/validators/auth_validators.dart';
import 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._sendPasswordReset)
    : super(const ForgotPasswordState());

  final SendPasswordReset _sendPasswordReset;

  Future<void> submit(String email) async {
    final emailError = AuthValidators.email(email);
    if (emailError != null) {
      emit(ForgotPasswordState(emailError: emailError));
      return;
    }

    emit(const ForgotPasswordState(status: ForgotPasswordStatus.loading));
    try {
      await _sendPasswordReset(email);
      if (isClosed) return;
      emit(const ForgotPasswordState(status: ForgotPasswordStatus.sent));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
