import 'package:equatable/equatable.dart';
import 'package:btc_business/features/public/models/auth_models.dart';

enum RegisterStatus {
  initial,
  // Step 1
  registerLoading,
  registerSuccess, // tempToken received — show email creation form
  registerFailure,
  // Step 2
  emailLoading,
  emailSuccess, // full registration done ✅
  emailFailure,
}

class RegisterState extends Equatable {
  final RegisterStatus status;
  final AccountMode mode;
  final RegisterData? registerData; // contains tempToken after step 1
  final CreatedEmailData? createdEmail; // set after step 2
  final String? errorMessage;
  final bool isPasswordVisible;
  final bool isEmailPasswordVisible;

  const RegisterState({
    this.status = RegisterStatus.initial,
    this.mode = AccountMode.personal,
    this.registerData,
    this.createdEmail,
    this.errorMessage,
    this.isPasswordVisible = false,
    this.isEmailPasswordVisible = false,
  });

  bool get isStepOneLoading => status == RegisterStatus.registerLoading;
  bool get isStepTwoLoading => status == RegisterStatus.emailLoading;
  bool get isLoading => isStepOneLoading || isStepTwoLoading;
  bool get isStepOneDone => status == RegisterStatus.registerSuccess;
  bool get isDone => status == RegisterStatus.emailSuccess;
  bool get isPersonal => mode == AccountMode.personal;

  RegisterState copyWith({
    RegisterStatus? status,
    AccountMode? mode,
    RegisterData? registerData,
    CreatedEmailData? createdEmail,
    String? errorMessage,
    bool? isPasswordVisible,
    bool? isEmailPasswordVisible,
  }) {
    return RegisterState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      registerData: registerData ?? this.registerData,
      createdEmail: createdEmail ?? this.createdEmail,
      errorMessage: errorMessage,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      isEmailPasswordVisible:
          isEmailPasswordVisible ?? this.isEmailPasswordVisible,
    );
  }

  @override
  List<Object?> get props => [
        status,
        mode,
        registerData,
        createdEmail,
        errorMessage,
        isPasswordVisible,
        isEmailPasswordVisible,
      ];
}
