import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import '../../domain/validators/auth_validators.dart';
import 'auth_notice.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register, this._notice) : super(const RegisterState());

  final Register _register;
  final AuthNotice _notice;

  Future<void> submit({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final invalid = RegisterState(
      nameError: AuthValidators.name(name),
      emailError: AuthValidators.email(email),
      passwordError: AuthValidators.password(password),
      confirmPasswordError: AuthValidators.confirmPassword(
        password,
        confirmPassword,
      ),
    );
    if (invalid != const RegisterState()) {
      emit(invalid);
      return;
    }

    emit(const RegisterState(status: RegisterStatus.loading));
    try {
      await _register(name: name, email: email, password: password);
      if (isClosed) return;
      emit(const RegisterState(status: RegisterStatus.success));
    } on Failure catch (failure) {
      if (isClosed) {
        // The router already left /register (the account existed for a
        // moment), so hand the error to the Login screen instead.
        _notice.post(failure.message);
        return;
      }
      emit(
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
