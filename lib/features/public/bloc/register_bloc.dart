import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:btc_business/features/public/models/auth_models.dart';
import 'package:btc_business/features/public/repositories/auth_repository.dart';
import 'register_event.dart';
import 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final AuthRepository _authRepository;

  RegisterBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const RegisterState()) {
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<CreateEmailSubmitted>(_onCreateEmailSubmitted);
    on<RegisterPasswordVisibilityToggled>(_onPasswordToggled);
    on<RegisterEmailPasswordVisibilityToggled>(_onEmailPasswordToggled);
    on<RegisterModeChanged>(_onModeChanged);
    on<RegisterReset>(_onReset);
  }

  // ── Step 1 ──────────────────────────────────────────────────────────────────
  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    emit(state.copyWith(
        status: RegisterStatus.registerLoading, errorMessage: null));
    try {
      final data = await _authRepository.register(event.request);
      emit(state.copyWith(
          status: RegisterStatus.registerSuccess, registerData: data));
    } catch (e) {
      emit(state.copyWith(
        status: RegisterStatus.registerFailure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  // ── Step 2 ──────────────────────────────────────────────────────────────────
  Future<void> _onCreateEmailSubmitted(
    CreateEmailSubmitted event,
    Emitter<RegisterState> emit,
  ) async {
    emit(state.copyWith(
        status: RegisterStatus.emailLoading, errorMessage: null));
    try {
      final emailData = await _authRepository.createEmailAccount(
        CreateEmailRequest(
          emailName: event.emailName.trim(),
          password: event.emailPassword,
        ),
      );
      emit(state.copyWith(
          status: RegisterStatus.emailSuccess, createdEmail: emailData));
    } catch (e) {
      emit(state.copyWith(
        status: RegisterStatus.emailFailure,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  void _onPasswordToggled(
    RegisterPasswordVisibilityToggled event,
    Emitter<RegisterState> emit,
  ) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void _onEmailPasswordToggled(
    RegisterEmailPasswordVisibilityToggled event,
    Emitter<RegisterState> emit,
  ) {
    emit(state.copyWith(
        isEmailPasswordVisible: !state.isEmailPasswordVisible));
  }

  void _onModeChanged(RegisterModeChanged event, Emitter<RegisterState> emit) {
    emit(state.copyWith(mode: event.mode));
  }

  void _onReset(RegisterReset event, Emitter<RegisterState> emit) {
    emit(const RegisterState());
  }
}
