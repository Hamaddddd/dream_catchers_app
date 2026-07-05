import 'package:get/get.dart';

import '../../features/account_setup/auth/view/email_password.dart';
import '../../features/account_setup/auth/view/get_started.dart';
import '../../features/account_setup/user_details/view/user_details.dart';
import '../../features/social_posting/model/post_model.dart';
import '../../features/social_posting/view/post_detail_screen.dart';
import '../../features/social_posting/view/posts_screen.dart';
import '../../di.dart';
import 'auth_gate.dart';
import 'route_args.dart';

abstract class AppRoutes {
  static const authGate = '/';
  static const getStarted = '/get-started';
  static const emailPassword = '/email-password';
  static const userDetails = '/user-details';
  static const posts = '/posts';
  static const postDetail = '/post-detail';

  static final pages = [
    GetPage(
      name: authGate,
      page: () => const AuthGate(),
    ),
    GetPage(
      name: getStarted,
      page: () => const GetStarted(),
    ),
    GetPage(
      name: emailPassword,
      page: () => EmailPasswordScreen(
        isSignUp: Get.arguments as bool? ?? false,
      ),
    ),
    GetPage(
      name: userDetails,
      page: () {
        final args = Get.arguments as UserDetailsArgs?;
        return UserDetailsScreen(initialEmail: args?.initialEmail);
      },
    ),
    GetPage(
      name: posts,
      page: () => const PostsScreen(),
    ),
    GetPage(
      name: postDetail,
      page: () => PostDetailScreen(post: Get.arguments as Post),
      binding: CommentsBinding(),
    ),
  ];

  static Bindings get initialBinding => InitialBinding();
}
