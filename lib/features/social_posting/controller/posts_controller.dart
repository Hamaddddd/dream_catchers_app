import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_navigator.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/error_handler.dart';
import '../../../core/utils/trending_util.dart';
import '../../../core/widgets/custom_dialog.dart';
import '../model/post_model.dart';

enum PostFeedMode { recent, trending }

class PostsController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  static const int pageSize = 10;

  final RxList<Post> posts = <Post>[].obs;
  final RxSet<String> likedPostIds = <String>{}.obs;
  final Rx<PostFeedMode> feedMode = PostFeedMode.recent.obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isCreatingPost = false.obs;
  final RxBool hasMorePosts = true.obs;

  int _currentPage = 0;
  List<Post> _trendingCache = [];

  @override
  void onInit() {
    super.onInit();
    fetchPosts(refresh: true);
  }

  Future<void> fetchPosts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      hasMorePosts.value = true;
      isLoading.value = true;
    } else {
      if (isLoadingMore.value || !hasMorePosts.value) return;
      isLoadingMore.value = true;
    }

    try {
      if (feedMode.value == PostFeedMode.trending) {
        await _fetchTrendingPosts(refresh: refresh);
      } else {
        await _fetchRecentPosts(refresh: refresh);
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('fetchPosts', e, stackTrace);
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

  Future<void> _fetchRecentPosts({required bool refresh}) async {
    final data = await _supabaseService.fetchPosts(
      page: _currentPage,
      limit: pageSize,
    );

    final fetched = data.map(Post.fromJson).toList();

    if (refresh) {
      posts.assignAll(fetched);
    } else {
      posts.addAll(fetched);
    }

    hasMorePosts.value = fetched.length >= pageSize;
    if (fetched.isNotEmpty) _currentPage++;
  }

  Future<void> _fetchTrendingPosts({required bool refresh}) async {
    if (refresh || _trendingCache.isEmpty) {
      final data = await _supabaseService.fetchRecentPostsForTrending();
      _trendingCache = TrendingUtil.sortByTrending(
        data.map(Post.fromJson).toList(),
      );
    }

    final from = refresh ? 0 : posts.length;
    final to = from + pageSize;
    final page = _trendingCache.sublist(
      from,
      to > _trendingCache.length ? _trendingCache.length : to,
    );

    if (refresh) {
      posts.assignAll(page);
    } else {
      posts.addAll(page);
    }

    hasMorePosts.value = to < _trendingCache.length;
  }

  Future<void> switchFeedMode(PostFeedMode mode) async {
    if (feedMode.value == mode) return;
    feedMode.value = mode;
    await fetchPosts(refresh: true);
  }

  Future<void> loadMorePosts() async {
    await fetchPosts(refresh: false);
  }

  Future<void> createPost({
    required BuildContext context,
    String? text,
    File? mediaFile,
    String? mediaType,
  }) async {
    final trimmedText = text?.trim();
    final hasText = trimmedText != null && trimmedText.isNotEmpty;
    final hasMedia = mediaFile != null && mediaType != null;

    if (!hasText && !hasMedia) {
      CustomDialog.show(
        context,
        title: 'Empty Post',
        message: 'Please add some text or attach media before posting.',
        isError: true,
      );
      return;
    }

    final userId = _supabaseService.currentUser?.id;
    if (userId == null) {
      CustomDialog.show(
        context,
        title: 'Not Signed In',
        message: 'Please sign in to create a post.',
        isError: true,
      );
      return;
    }

    isCreatingPost.value = true;
    try {
      String? mediaUrl;
      if (hasMedia) {
        mediaUrl = await _supabaseService.uploadPostMedia(
          file: mediaFile,
          mediaType: mediaType,
        );
      }

      final response = await _supabaseService.createPost(
        userId: userId,
        text: hasText ? trimmedText : null,
        mediaUrl: mediaUrl,
        mediaType: mediaType,
      );

      final newPost = Post.fromJson(response);
      posts.insert(0, newPost);
      _trendingCache.insert(0, newPost);

      if (context.mounted) AppNavigator.pop();
    } catch (e, stackTrace) {
      ErrorHandler.logError('createPost', e, stackTrace);
      if (context.mounted) {
        CustomDialog.show(
          context,
          title: 'Post Failed',
          message: e.toString().contains('50 MB')
              ? 'File size exceeds the 50 MB limit. Please choose a smaller file.'
              : ErrorHandler.getFriendlyDatabaseMessage(e),
          isError: true,
        );
      }
    } finally {
      isCreatingPost.value = false;
    }
  }

  bool isPostLiked(String postId) => likedPostIds.contains(postId);

  Future<void> toggleLike(Post post) async {
    final isLiked = likedPostIds.contains(post.id);
    final newCount = isLiked ? post.likesCount - 1 : post.likesCount + 1;

    if (newCount < 0) return;

    try {
      if (isLiked) {
        likedPostIds.remove(post.id);
      } else {
        likedPostIds.add(post.id);
      }

      _updatePostInLists(post.copyWith(likesCount: newCount));

      await _supabaseService.updatePostLikeCount(
        postId: post.id,
        newCount: newCount,
      );
    } catch (e, stackTrace) {
      if (isLiked) {
        likedPostIds.add(post.id);
      } else {
        likedPostIds.remove(post.id);
      }
      _updatePostInLists(post);
      ErrorHandler.logError('toggleLike', e, stackTrace);
    }
  }

  Future<void> sharePost(Post post) async {
    try {
      final newCount = post.sharesCount + 1;
      _updatePostInLists(post.copyWith(sharesCount: newCount));

      await _supabaseService.incrementShareCount(
        postId: post.id,
        currentCount: post.sharesCount,
      );
    } catch (e, stackTrace) {
      _updatePostInLists(post);
      ErrorHandler.logError('sharePost', e, stackTrace);
      if (Get.context != null && Get.context!.mounted) {
        CustomDialog.show(
          Get.context!,
          title: 'Share Failed',
          message: ErrorHandler.getFriendlyDatabaseMessage(e),
          isError: true,
        );
      }
    }
  }

  void incrementCommentCount(String postId) {
    final post = posts.firstWhereOrNull((p) => p.id == postId);
    if (post != null) {
      _updatePostInLists(
        post.copyWith(commentsCount: post.commentsCount + 1),
      );
    }
  }

  void _updatePostInLists(Post updated) {
    final index = posts.indexWhere((p) => p.id == updated.id);
    if (index != -1) posts[index] = updated;

    final trendingIndex = _trendingCache.indexWhere((p) => p.id == updated.id);
    if (trendingIndex != -1) _trendingCache[trendingIndex] = updated;
  }
}
