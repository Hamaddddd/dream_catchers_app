import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorHandler {
  static void logError(String context, Object error, [StackTrace? stackTrace]) {
    debugPrint('==================================================');
    debugPrint('[ERROR] in $context:');
    debugPrint('Details: $error');
    if (stackTrace != null) {
      debugPrint('StackTrace: $stackTrace');
    }
    debugPrint('==================================================');
  }

  static String getFriendlyAuthMessage(Object error) {
    if (error is AuthException) {
      final message = error.message.toLowerCase();
      final statusCode = error.statusCode;

      if (statusCode == '400' && (message.contains('credentials') || message.contains('invalid grant'))) {
        return 'The email or password you entered is incorrect. Please try again.';
      }
      if (message.contains('already registered') || message.contains('already exists') || error.code == 'user_already_exists') {
        return 'An account with this email address already exists. Please try signing in instead.';
      }
      if (message.contains('password should be at least') || error.code == 'weak_password') {
        return 'Your password is too weak. Please use a stronger password with at least 6 characters.';
      }
      if (message.contains('invalid email') || error.code == 'invalid_email') {
        return 'Please enter a valid email address.';
      }
      if (message.contains('not confirmed') || error.code == 'email_not_confirmed') {
        return 'Your email address has not been verified yet. Please check your inbox for the confirmation link.';
      }
      if (message.contains('too many requests') || statusCode == '429') {
        return 'Too many attempts. Please wait a moment and try again.';
      }
      if (message.contains('network') || message.contains('connect')) {
        return 'A network error occurred. Please check your internet connection and try again.';
      }
      
      return error.message;
    }
    
    final errMsg = error.toString().toLowerCase();
    if (errMsg.contains('network') || errMsg.contains('socketexception') || errMsg.contains('failed host lookup')) {
      return 'Network connection error. Please check your internet connection and try again.';
    }

    return 'An unexpected error occurred. Please try again.';
  }

  static String getFriendlyDatabaseMessage(Object error) {
    if (error is PostgrestException) {
      // 23505 is unique violation code in Postgres
      if (error.code == '23505') {
        final details = error.details?.toString().toLowerCase() ?? '';
        if (details.contains('username')) {
          return 'This username is already taken. Please choose a different one.';
        }
        if (details.contains('email')) {
          return 'This email address is already in use.';
        }
        return 'Username already exists. Please choose a different one.';
      }
      
      if (error.code == '42501') {
        return 'You do not have permission to save these details. Please sign in again.';
      }

      final message = error.message.toLowerCase();
      if (message.contains('network') || message.contains('connect')) {
        return 'A network error occurred. Please check your internet connection and try again.';
      }

      return error.message;
    }

    final errMsg = error.toString().toLowerCase();
    if (errMsg.contains('network') || errMsg.contains('socketexception') || errMsg.contains('failed host lookup')) {
      return 'Network connection error. Please check your internet connection and try again.';
    }
    
    return 'Failed to save your details. Please check your internet connection and try again.';
  }
}
