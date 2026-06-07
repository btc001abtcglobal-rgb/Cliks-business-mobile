// ─── Auth Models ─────────────────────────────────────────────────────────────
// Matches the login API at: POST https://api.bnxmail.com/api/auth/login

class LoginRequest {
  final String email;
  final String password;

  const LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

// ─── Nested models ─────────────────────────────────────────────────────────

class UserMetadata {
  final int? userId;
  final String? role;

  const UserMetadata({this.userId, this.role});

  factory UserMetadata.fromJson(Map<String, dynamic> json) => UserMetadata(
        userId: json['userId'] as int?,
        role: json['role'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'role': role,
      };
}

class Mailbox {
  final int? emailId;
  final String? email;
  final bool? isPrimary;

  const Mailbox({this.emailId, this.email, this.isPrimary});

  factory Mailbox.fromJson(Map<String, dynamic> json) => Mailbox(
        emailId: json['emailId'] as int?,
        email: json['email'] as String?,
        isPrimary: json['isPrimary'] as bool?,
      );

  Map<String, dynamic> toJson() => {
        'emailId': emailId,
        'email': email,
        'isPrimary': isPrimary,
      };
}

class LoginData {
  final String accessToken;
  final String refreshToken;
  final int? accessTokenExpiresIn;
  final int? refreshTokenExpiresIn;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? accountType;
  final bool? isAutoUpgraded;
  final UserMetadata? userMetadata;
  final List<Mailbox> mailboxes;

  const LoginData({
    required this.accessToken,
    required this.refreshToken,
    this.accessTokenExpiresIn,
    this.refreshTokenExpiresIn,
    this.username,
    this.firstName,
    this.lastName,
    this.accountType,
    this.isAutoUpgraded,
    this.userMetadata,
    this.mailboxes = const [],
  });

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
        accessToken: json['accessToken'] as String? ?? '',
        refreshToken: json['refreshToken'] as String? ?? '',
        accessTokenExpiresIn: json['accessTokenExpiresIn'] as int?,
        refreshTokenExpiresIn: json['refreshTokenExpiresIn'] as int?,
        username: json['username'] as String?,
        firstName: json['firstName'] as String?,
        lastName: json['lastName'] as String?,
        accountType: json['accountType'] as String?,
        isAutoUpgraded: json['isAutoUpgraded'] as bool?,
        userMetadata: json['userMetadata'] != null
            ? UserMetadata.fromJson(
                json['userMetadata'] as Map<String, dynamic>)
            : null,
        mailboxes: (json['mailboxes'] as List<dynamic>? ?? [])
            .map((e) => Mailbox.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'accessTokenExpiresIn': accessTokenExpiresIn,
        'refreshTokenExpiresIn': refreshTokenExpiresIn,
        'username': username,
        'firstName': firstName,
        'lastName': lastName,
        'accountType': accountType,
        'isAutoUpgraded': isAutoUpgraded,
        'userMetadata': userMetadata?.toJson(),
        'mailboxes': mailboxes.map((e) => e.toJson()).toList(),
      };

  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return username ?? 'User';
  }
}

class LoginResponse {
  final bool success;
  final String message;
  final int? timestamp;
  final LoginData? data;

  const LoginResponse({
    required this.success,
    required this.message,
    this.timestamp,
    this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        success: json['success'] as bool? ?? false,
        message: json['message'] as String? ?? '',
        timestamp: json['timestamp'] as int?,
        data: json['data'] != null
            ? LoginData.fromJson(json['data'] as Map<String, dynamic>)
            : null,
      );
}

// ─── Register Models ──────────────────────────────────────────────────────────
// POST https://api.bnxmail.com/api/auth/register

enum AccountMode { personal, business }

class RegisterRequest {
  final AccountMode mode;

  // PERSONAL fields
  final String? firstName;
  final String? lastName;
  final String? dob; // "YYYY-MM-DD"

  // BUSINESS fields
  final String? businessName;
  final String? domain;
  final String? ownerFirstName;
  final String? ownerLastName;

  // Shared fields
  final String username;
  final String password;

  const RegisterRequest({
    required this.mode,
    required this.username,
    required this.password,
    this.firstName,
    this.lastName,
    this.dob,
    this.businessName,
    this.domain,
    this.ownerFirstName,
    this.ownerLastName,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'mode': mode == AccountMode.personal ? 'PERSONAL' : 'BUSINESS',
      'username': username,
      'password': password,
    };
    if (mode == AccountMode.personal) {
      if (firstName != null) map['firstName'] = firstName;
      if (lastName != null) map['lastName'] = lastName;
      if (dob != null) map['dob'] = dob;
    } else {
      if (businessName != null) map['businessName'] = businessName;
      if (domain != null) map['domain'] = domain;
      if (ownerFirstName != null) map['ownerFirstName'] = ownerFirstName;
      if (ownerLastName != null) map['ownerLastName'] = ownerLastName;
    }
    return map;
  }
}

class RegisterData {
  final String tempToken;
  final String? accountType;
  final int? userId;

  const RegisterData({
    required this.tempToken,
    this.accountType,
    this.userId,
  });

  factory RegisterData.fromJson(Map<String, dynamic> json) => RegisterData(
        tempToken: json['tempToken'] as String? ?? '',
        accountType: json['accountType'] as String?,
        userId: json['userId'] as int?,
      );
}

class RegisterResponse {
  final bool success;
  final String message;
  final RegisterData? data;

  const RegisterResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      RegisterResponse(
        success: json['success'] as bool? ?? false,
        message: json['message'] as String? ?? '',
        data: json['data'] != null
            ? RegisterData.fromJson(json['data'] as Map<String, dynamic>)
            : null,
      );
}

// ─── Create Email Models ──────────────────────────────────────────────────────
// POST https://api.bnxmail.com/api/emails/create  (Bearer: tempToken)

class CreateEmailRequest {
  final String emailName;
  final String password;

  const CreateEmailRequest({required this.emailName, required this.password});

  Map<String, dynamic> toJson() => {
        'emailName': emailName,
        'password': password,
      };
}

class CreatedEmailData {
  final String? email;
  final bool? isPrimary;
  final int? emailId;

  const CreatedEmailData({this.email, this.isPrimary, this.emailId});

  factory CreatedEmailData.fromJson(Map<String, dynamic> json) =>
      CreatedEmailData(
        email: json['email'] as String?,
        isPrimary: json['isPrimary'] as bool?,
        emailId: json['emailId'] as int?,
      );
}

class CreateEmailResponse {
  final bool success;
  final String message;
  final CreatedEmailData? data;

  const CreateEmailResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory CreateEmailResponse.fromJson(Map<String, dynamic> json) =>
      CreateEmailResponse(
        success: json['success'] as bool? ?? false,
        message: json['message'] as String? ?? '',
        data: json['data'] != null
            ? CreatedEmailData.fromJson(json['data'] as Map<String, dynamic>)
            : null,
      );
}

