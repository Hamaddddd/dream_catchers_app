import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/supabase_service.dart';
import 'app_navigator.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirect());
  }

  Future<void> _redirect() async {
    if (!mounted) return;

    final supabaseService = Get.find<SupabaseService>();

    if (supabaseService.hasAuthenticatedSession) {
      final hasProfile = await supabaseService.userDetailsExist();
      if (!mounted) return;

      final email = supabaseService.currentUser?.email;

      if (hasProfile) {
        AppNavigator.toPosts();
      } else {
        AppNavigator.toUserDetails(initialEmail: email);
      }
    } else {
      AppNavigator.toGetStarted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
