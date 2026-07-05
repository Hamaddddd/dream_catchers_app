import 'package:get/get.dart';

import 'core/services/supabase_service.dart';
import 'features/account_setup/auth/controller/auth_controller.dart';
import 'features/account_setup/user_details/controller/user_details_controller.dart';
import 'features/social_posting/controller/comments_controller.dart';
import 'features/social_posting/controller/posts_controller.dart';
import 'features/social_posting/model/post_model.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SupabaseService(), fenix: true);
    Get.lazyPut(() => AuthController(), fenix: true);
    Get.lazyPut(() => UserDetailsController(), fenix: true);
    Get.lazyPut(() => PostsController(), fenix: true);
  }
}

class CommentsBinding extends Bindings {
  @override
  void dependencies() {
    final post = Get.arguments as Post;
    Get.put(CommentsController(postId: post.id));
  }
}

Future<void> init() async {
  InitialBinding().dependencies();
}
