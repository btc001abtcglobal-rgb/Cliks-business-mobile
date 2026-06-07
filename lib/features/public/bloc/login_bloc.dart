import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:btc_business/features/public/repositories/auth_repository.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository _authRepository;

  LoginBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const LoginState()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginPasswordVisibilityToggled>(_onPasswordToggled);
    on<LoginReset>(_onReset);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(state.copyWith(status: LoginStatus.loading, errorMessage: null));

    try {
      final userData = await _authRepository.login(
        email: event.email.trim(),
        password: event.password,
      );
      emit(state.copyWith(status: LoginStatus.success, user: userData));
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: message,
      ));
    }
  }

  void _onPasswordToggled(
    LoginPasswordVisibilityToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void _onReset(LoginReset event, Emitter<LoginState> emit) {
    emit(const LoginState());
  }
}
