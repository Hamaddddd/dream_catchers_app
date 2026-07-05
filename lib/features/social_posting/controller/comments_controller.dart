import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/widgets/custom_dialog.dart';
import '../model/comment_model.dart';
import 'posts_controller.dart';

class CommentsController extends GetxController {
  CommentsController({required this.postId});

  final String postId;
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  static const int pageSize = 20;

  final RxList<Comment> comments = <Comment>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool hasMoreComments = true.obs;

  int _currentPage = 0;

  @override
  void onInit() {
    super.onInit();
    fetchComments(refresh: true);
  }

  Future<void> fetchComments({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      hasMoreComments.value = true;
      isLoading.value = true;
    } else {
      if (isLoadingMore.value || !hasMoreComments.value) return;
      isLoadingMore.value = true;
    }

    try {
      final data = await _supabaseService.fetchComments(
        postId: postId,
        page: _currentPage,
        limit: pageSize,
      );

      final fetched = data.map(Comment.fromJson).toList();

      if (refresh) {
        comments.assignAll(fetched);
      } else {
        comments.addAll(fetched);
      }

      hasMoreComments.value = fetched.length >= pageSize;
      if (fetched.isNotEmpty) _currentPage++;
    } catch (e, stackTrace) {
      ErrorHandler.logError('fetchComments', e, stackTrace);
      if (Get.context != null && Get.context!.mounted) {
        CustomDialog.show(
          Get.context!,
          title: 'Error',
          message: ErrorHandler.getFriendlyDatabaseMessage(e),
          isError: true,
        );
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreComments() async {
    await fetchComments(refresh: false);
  }

  Future<bool> addComment(BuildContext context, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      CustomDialog.show(
        context,
        title: 'Empty Comment',
        message: 'Please write something before posting.',
        isError: true,
      );
      return false;
    }

    final userId = _supabaseService.currentUser?.id;
    if (userId == null) {
      CustomDialog.show(
        context,
        title: 'Not Signed In',
        message: 'Please sign in to comment on posts.',
        isError: true,
      );
      return false;
    }

    isSubmitting.value = true;
    try {
      final post = Get.isRegistered<PostsController>()
          ? Get.find<PostsController>().posts.firstWhereOrNull(
                (p) => p.id == postId,
              )
          : null;

      final response = await _supabaseService.createComment(
        postId: postId,
        userId: userId,
        comment: trimmed,
        currentCommentsCount: post?.commentsCount ?? 0,
      );

      final newComment = Comment.fromJson(response);
      comments.insert(0, newComment);

      if (Get.isRegistered<PostsController>()) {
        Get.find<PostsController>().incrementCommentCount(postId);
      }

      return true;
    } catch (e, stackTrace) {
      ErrorHandler.logError('addComment', e, stackTrace);
      if (context.mounted) {
        CustomDialog.show(
          context,
          title: 'Comment Failed',
          message: ErrorHandler.getFriendlyDatabaseMessage(e),
          isError: true,
        );
      }
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
