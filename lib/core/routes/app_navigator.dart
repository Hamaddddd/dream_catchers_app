import 'package:get/get.dart';

import '../../features/social_posting/model/post_model.dart';
import 'app_routes.dart';
import 'route_args.dart';

class AppNavigator {
  AppNavigator._();

  static void toGetStarted() {
    Get.offAllNamed(AppRoutes.getStarted);
  }

  static void toEmailPassword({required bool isSignUp}) {
    Get.toNamed(AppRoutes.emailPassword, arguments: isSignUp);
  }

  static void toUserDetails({String? initialEmail}) {
    Get.offAllNamed(
      AppRoutes.userDetails,
      arguments: UserDetailsArgs(initialEmail: initialEmail),
    );
  }

  static void toPosts() {
    Get.offAllNamed(AppRoutes.posts);
  }

  static void toPostDetail(Post post) {
    Get.toNamed(AppRoutes.postDetail, arguments: post);
  }

  static void pop() {
    Get.back();
  }
}
