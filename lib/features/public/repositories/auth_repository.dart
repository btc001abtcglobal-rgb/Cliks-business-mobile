import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:btc_business/features/public/models/auth_models.dart';
import 'package:btc_business/core/utils/logger.dart';
import 'package:btc_business/core/config/env.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:btc_business/core/navigation/screen_manager.dart';
import 'package:btc_business/features/dashboard/screens/dashboard_screen.dart';
import 'package:btc_business/features/profile/screens/profile_screen.dart';
import 'package:btc_business/features/wallet/dashboard/screens/payments_hub_screen.dart';
import 'package:btc_business/features/social/screens/social_screen.dart';

class AuthRepository {
  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  static const String _baseUrl = 'https://api.bnxmail.com/api/auth';
  static const _storage = FlutterSecureStorage();

  String? _accessToken;
  String? _refreshToken;
  LoginData? _currentUser;

  String? get accessToken => _accessToken;
  LoginData? get currentUser => _currentUser;
  bool get isLoggedIn => _accessToken != null && _accessToken!.isNotEmpty;

  Future<String?> getValidToken() async {
    if (_accessToken != null && _accessToken!.isNotEmpty) {
      return _accessToken;
    }
    final success = await tryAutoLogin();
    if (success) {
      return _accessToken;
    }
    return null;
  }

  Future<bool>? _autoLoginFuture;

  Future<bool> tryAutoLogin() async {
    if (_autoLoginFuture != null) {
      _log('Waiting for existing auto-login future...');
      return _autoLoginFuture!;
    }

    final autoLoginJob = () async {
      try {
        final token = await _storage.read(key: 'access_token');
        final refresh = await _storage.read(key: 'refresh_token');
        final userJson = await _storage.read(key: 'current_user');

        if (token != null && refresh != null && userJson != null) {
          _accessToken = token;
          _refreshToken = refresh;
          _currentUser = LoginData.fromJson(jsonDecode(userJson));
          _log('Auto-login successful: restored dynamic session.');
          return true;
        }
      } catch (e) {
        _log('Auto-login failed: $e');
      }
      return false;
    }();

    _autoLoginFuture = autoLoginJob;
    return autoLoginJob;
  }

  Future<LoginData> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/login');
    final body = LoginRequest(email: email, password: password).toJson();

    _log('POST $url  body: $body');

    http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on HttpException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Network error: $e');
    }

    _log('Response ${response.statusCode}: ${response.body}');

    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Invalid server response. Please try again.');
    }

    final loginResponse = LoginResponse.fromJson(decoded);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (loginResponse.success && loginResponse.data != null) {
        final bnxToken = loginResponse.data!.accessToken;
        
        final cliksUrl = Uri.parse('${Env.baseUrl}/auth/sso');
        final ssoBody = {
          'bnxToken': bnxToken,
          'appType': 'BUSINESS',
        };
        
        _log('Initiating CLIKS SSO Exchange POST $cliksUrl body: $ssoBody');
        
        http.Response ssoResponse;
        try {
          ssoResponse = await http.post(
            cliksUrl,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(ssoBody),
          ).timeout(const Duration(seconds: 30));
        } catch (e) {
          throw Exception('Failed to synchronize with CLIKS financial gateway: $e');
        }
        
        _log('CLIKS SSO Response ${ssoResponse.statusCode}: ${ssoResponse.body}');
        
        if (ssoResponse.statusCode >= 200 && ssoResponse.statusCode < 300) {
          final ssoDecoded = jsonDecode(ssoResponse.body) as Map<String, dynamic>;
          if (ssoDecoded['success'] == true && ssoDecoded['data'] != null) {
            final ssoData = ssoDecoded['data'] as Map<String, dynamic>;
            _accessToken = ssoData['accessToken'] as String;
            _refreshToken = ssoData['refreshToken'] as String;
            
            _currentUser = LoginData(
              accessToken: _accessToken!,
              refreshToken: _refreshToken!,
              accessTokenExpiresIn: loginResponse.data!.accessTokenExpiresIn,
              refreshTokenExpiresIn: loginResponse.data!.refreshTokenExpiresIn,
              username: loginResponse.data!.username,
              firstName: loginResponse.data!.firstName,
              lastName: loginResponse.data!.lastName,
              accountType: loginResponse.data!.accountType,
              isAutoUpgraded: loginResponse.data!.isAutoUpgraded,
              userMetadata: loginResponse.data!.userMetadata,
              mailboxes: loginResponse.data!.mailboxes,
            );

            await _storage.write(key: 'access_token', value: _accessToken);
            await _storage.write(key: 'refresh_token', value: _refreshToken);
            await _storage.write(key: 'current_user', value: jsonEncode(_currentUser!.toJson()));

            return _currentUser!;
          } else {
            throw Exception(ssoDecoded['message'] as String? ?? 'SSO Sync failed.');
          }
        } else {
          Map<String, dynamic> ssoDecodedError;
          try {
            ssoDecodedError = jsonDecode(ssoResponse.body) as Map<String, dynamic>;
          } catch (_) {
            throw Exception('SSO sync failed with status ${ssoResponse.statusCode}');
          }
          final errMsg = ssoDecodedError['message'] as String? ??
              ssoDecodedError['error']?.toString() ??
              'SSO Sync failed (${ssoResponse.statusCode})';
          throw Exception(errMsg);
        }
      }
      throw Exception(loginResponse.message.isNotEmpty
          ? loginResponse.message
          : 'Login failed. Please try again.');
    }

    final errMsg = decoded['message'] as String? ??
        decoded['error']?.toString() ??
        'Login failed (${response.statusCode})';
    throw Exception(errMsg);
  }

  Future<void>? _ongoingRefresh;

  Future<void> refreshToken() async {
    if (_ongoingRefresh != null) {
      _log('Refresh already in progress. Waiting for existing refresh...');
      return _ongoingRefresh!;
    }

    final refreshJob = () async {
      try {
        if (_refreshToken == null || _refreshToken!.isEmpty) {
          _log('Memory refresh token missing. Restoring from storage...');
          _refreshToken = await _storage.read(key: 'refresh_token');
        }

        if (_refreshToken == null || _refreshToken!.isEmpty) {
          _log('Refresh token not found in secure storage. Rejecting refresh request.');
          throw Exception('No refresh token available');
        }

        final url = Uri.parse('${Env.baseUrl}/auth/refresh');
        _log('POST $url requesting token refresh');

        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'refreshToken': _refreshToken}),
        );

        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        if (response.statusCode == 200 && decoded['success'] == true) {
          _log('Token refresh successful from backend.');
          final data = decoded['data'] as Map<String, dynamic>?;
          _accessToken = data?['accessToken'] as String? ?? _accessToken;
          _refreshToken = data?['refreshToken'] as String? ?? _refreshToken;

          await _storage.write(key: 'access_token', value: _accessToken);
          await _storage.write(key: 'refresh_token', value: _refreshToken);

          if (_currentUser != null) {
            _currentUser = LoginData(
              accessToken: _accessToken!,
              refreshToken: _refreshToken!,
              accessTokenExpiresIn: _currentUser!.accessTokenExpiresIn,
              refreshTokenExpiresIn: _currentUser!.refreshTokenExpiresIn,
              username: _currentUser!.username,
              firstName: _currentUser!.firstName,
              lastName: _currentUser!.lastName,
              accountType: _currentUser!.accountType,
              isAutoUpgraded: _currentUser!.isAutoUpgraded,
              userMetadata: _currentUser!.userMetadata,
              mailboxes: _currentUser!.mailboxes,
            );
            await _storage.write(key: 'current_user', value: jsonEncode(_currentUser!.toJson()));
          }
        } else {
          _log('Refresh rejected by backend. StatusCode: ${response.statusCode}. Decoded: $decoded');
          await logout();
          throw Exception('Session expired. Please log in again.');
        }
      } finally {
        _ongoingRefresh = null;
      }
    }();

    _ongoingRefresh = refreshJob;
    return refreshJob;
  }

  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;
    _ongoingRefresh = null;
    _autoLoginFuture = null;

    // Clear Screen Cache to avoid state leaks
    ScreenManager.clear();

    // Clear API static caches
    ProfileScreen.clearCache();
    DashboardScreen.clearCache();
    PaymentsHubScreen.clearCache();
    SocialScreen.clearCache();

    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'current_user');
  }

  String? _tempToken;
  String? get tempToken => _tempToken;

  Future<RegisterData> register(RegisterRequest request) async {
    final url = Uri.parse('$_baseUrl/register');
    _log('POST $url  body: ${request.toJson()}');

    http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(const Duration(seconds: 30));
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } catch (e) {
      throw Exception('Network error: $e');
    }

    _log('Response ${response.statusCode}: ${response.body}');
    final decoded = _decodeBody(response.body);
    final registerResponse = RegisterResponse.fromJson(decoded);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (registerResponse.success && registerResponse.data != null) {
        _tempToken = registerResponse.data!.tempToken;
        return registerResponse.data!;
      }
      throw Exception(registerResponse.message.isNotEmpty
          ? registerResponse.message
          : 'Registration failed. Please try again.');
    }

    throw Exception(decoded['message'] as String? ??
        'Registration failed (${response.statusCode})');
  }

  Future<CreatedEmailData> createEmailAccount(
      CreateEmailRequest request) async {
    if (_tempToken == null || _tempToken!.isEmpty) {
      throw Exception('Missing temp token. Please restart registration.');
    }

    final url = Uri.parse('https://api.bnxmail.com/api/emails/create');
    _log('POST $url  body: ${request.toJson()}');

    http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $_tempToken',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(const Duration(seconds: 30));
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } catch (e) {
      throw Exception('Network error: $e');
    }

    _log('Response ${response.statusCode}: ${response.body}');
    final decoded = _decodeBody(response.body);
    final emailResponse = CreateEmailResponse.fromJson(decoded);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (emailResponse.success && emailResponse.data != null) {
        _tempToken = null;
        return emailResponse.data!;
      }
      throw Exception(emailResponse.message.isNotEmpty
          ? emailResponse.message
          : 'Email creation failed. Please try again.');
    }

    throw Exception(decoded['message'] as String? ??
        'Email creation failed (${response.statusCode})');
  }

  Map<String, dynamic> _decodeBody(String body) {
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Invalid server response. Please try again.');
    }
  }

  void _log(String message) {
    AppLogger.secureLog('AuthRepository', message);
  }
}
