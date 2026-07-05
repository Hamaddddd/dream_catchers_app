import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/services/supabase_service.dart';
import '../../../../../core/widgets/custom_dialog.dart';
import '../../../../../core/utils/error_handler.dart';

class UserDetailsController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();
  
  final RxBool isLoading = false.obs;

  Future<bool> saveUserDetails(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    isLoading.value = true;
    try {
      if (!_supabaseService.hasAuthenticatedSession) {
        throw const AuthException(
          'You must be signed in with a valid session to save your profile. '
          'Please verify your email and sign in first.',
        );
      }

      await _supabaseService.insertUserDetails(data);
      isLoading.value = false;
      return true;
    } catch (e, stackTrace) {
      isLoading.value = false;
      ErrorHandler.logError('saveUserDetails', e, stackTrace);
      if (context.mounted) {
        CustomDialog.show(
          context,
          title: 'Error Saving Profile',
          message: ErrorHandler.getFriendlyDatabaseMessage(e),
          isError: true,
        );
      }
      return false;
    }
  }
}
