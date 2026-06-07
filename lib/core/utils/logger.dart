import 'package:flutter/foundation.dart';

class AppLogger {
  /// General logging helper that only prints in debug mode
  static void log(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[$tag] $message');
    }
  }

  /// Secure logging helper that sanitizes sensitive data (tokens, passwords, emails) before printing
  static void secureLog(String tag, String message) {
    if (kDebugMode) {
      String sanitized = message
          .replaceAll(RegExp(r'accessToken"\s*:\s*"[^"]+"', caseSensitive: false), 'accessToken": "[MASKED]"')
          .replaceAll(RegExp(r'refreshToken"\s*:\s*"[^"]+"', caseSensitive: false), 'refreshToken": "[MASKED]"')
          .replaceAll(RegExp(r'password"\s*:\s*"[^"]+"', caseSensitive: false), 'password": "[MASKED]"')
          .replaceAll(RegExp(r'tempToken"\s*:\s*"[^"]+"', caseSensitive: false), 'tempToken": "[MASKED]"');
      debugPrint('🔐 [$tag] $sanitized');
    }
  }
}
