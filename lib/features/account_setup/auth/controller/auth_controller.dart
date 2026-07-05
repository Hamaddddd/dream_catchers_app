import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/services/supabase_service.dart';
import '../../../../../core/widgets/custom_dialog.dart';
import '../../../../../core/utils/error_handler.dart';

class AuthController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();
  
  final RxBool isLoading = false.obs;

  Future<bool> userHasProfile() => _supabaseService.userDetailsExist();

  Future<bool> signUp(BuildContext context, String email, String password) async {
    isLoading.value = true;
      try {
        final response = await _supabaseService.signUpWithEmail(
          email: email,
          password: password,
        );
        
        if (response.user != null &&
            (response.user!.identities == null || response.user!.identities!.isEmpty)) {
          throw const AuthException(
            'An account with this email address already exists. Please try signing in instead.',
            code: 'user_already_exists',
          );
        }
      
      isLoading.value = false;
      return response.user != null;
    } catch (e, stackTrace) {
      isLoading.value = false;
      ErrorHandler.logError('signUp', e, stackTrace);
      if (context.mounted) {
        CustomDialog.show(
          context,
          title: 'Sign Up Error',
          message: ErrorHandler.getFriendlyAuthMessage(e),
          isError: true,
        );
      }
      return false;
    }
  }

  Future<bool> signIn(BuildContext context, String email, String password) async {
    isLoading.value = true;
    try {
      final response = await _supabaseService.signInWithEmail(
        email: email,
        password: password,
      );
      
      final user = response.user;
      if (user != null) {
        if (user.emailConfirmedAt == null) {
          await _supabaseService.signOut();
          isLoading.value = false;
          
          if (context.mounted) {
            CustomDialog.show(
              context,
              title: 'Email Not Verified',
              message: 'Please verify your email address before signing in. Check your inbox for the confirmation link.',
              isError: true,
            );
          }
          return false;
        }
        isLoading.value = false;
        return true;
      }
      isLoading.value = false;
      return false;
    } catch (e, stackTrace) {
      isLoading.value = false;
      ErrorHandler.logError('signIn', e, stackTrace);
      if (context.mounted) {
        CustomDialog.show(
          context,
          title: 'Sign In Error',
          message: ErrorHandler.getFriendlyAuthMessage(e),
          isError: true,
        );
      }
      return false;
    }
  }

  Future<void> signOut(BuildContext context) async {
    isLoading.value = true;
    try {
      await _supabaseService.signOut();
      isLoading.value = false;
    } catch (e, stackTrace) {
      isLoading.value = false;
      ErrorHandler.logError('signOut', e, stackTrace);
      if (context.mounted) {
        CustomDialog.show(
          context,
          title: 'Sign Out Error',
          message: ErrorHandler.getFriendlyAuthMessage(e),
          isError: true,
        );
      }
    }
  }
}