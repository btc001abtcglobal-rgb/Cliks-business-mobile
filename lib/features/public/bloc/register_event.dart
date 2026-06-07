import 'package:equatable/equatable.dart';
import 'package:btc_business/features/public/models/auth_models.dart';

abstract class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

/// Step 1: User fills form and submits — triggers POST /api/auth/register
class RegisterSubmitted extends RegisterEvent {
  final RegisterRequest request;
  const RegisterSubmitted(this.request);

  @override
  List<Object?> get props => [request];
}

/// Step 2: User sets email name and password — triggers POST /api/emails/create
class CreateEmailSubmitted extends RegisterEvent {
  final String emailName;
  final String emailPassword;

  const CreateEmailSubmitted({
    required this.emailName,
    required this.emailPassword,
  });

  @override
  List<Object?> get props => [emailName, emailPassword];
}

class RegisterPasswordVisibilityToggled extends RegisterEvent {
  const RegisterPasswordVisibilityToggled();
}

class RegisterEmailPasswordVisibilityToggled extends RegisterEvent {
  const RegisterEmailPasswordVisibilityToggled();
}

class RegisterReset extends RegisterEvent {
  const RegisterReset();
}

class RegisterModeChanged extends RegisterEvent {
  final AccountMode mode;
  const RegisterModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}
