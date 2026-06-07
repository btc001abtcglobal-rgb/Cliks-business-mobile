import 'package:equatable/equatable.dart';
import 'package:btc_business/features/public/models/auth_models.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  final LoginStatus status;
  final LoginData? user;
  final String? errorMessage;
  final bool isPasswordVisible;

  const LoginState({
    this.status = LoginStatus.initial,
    this.user,
    this.errorMessage,
    this.isPasswordVisible = false,
  });

  bool get isLoading => status == LoginStatus.loading;
  bool get isSuccess => status == LoginStatus.success;
  bool get isFailure => status == LoginStatus.failure;

  LoginState copyWith({
    LoginStatus? status,
    LoginData? user,
    String? errorMessage,
    bool? isPasswordVisible,
  }) {
    return LoginState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
    );
  }

  @override
  List<Object?> get props =>
      [status, user, errorMessage, isPasswordVisible];
}
