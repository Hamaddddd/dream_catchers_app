import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/text_styles.dart';
import '../../../core/widgets/custom_dialog.dart';
import 'package:dream_catchers_app/core/routes/app_navigator.dart';
import '../../account_setup/auth/controller/auth_controller.dart';
import '../controller/posts_controller.dart';
import '../view/create_post_sheet.dart';
import '../widgets/create_post_bar.dart';
import '../widgets/post_card.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final _scrollController = ScrollController();
  late final PostsController _postsController;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('en_short', timeago.EnShortMessages());
    _postsController = Get.find<PostsController>();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _postsController.loadMorePosts();
    }
  }

  void _openCreatePost() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const CreatePostSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text('Posts', style: TextStyles.postsTitle),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.black),
            tooltip: 'Logout',
            onPressed: () async {
              final confirm = await CustomDialog.showConfirmation(
                context,
                title: 'Confirm Logout',
                message: 'Are you sure you want to log out of your account?',
                confirmButtonText: 'Logout',
                cancelButtonText: 'Cancel',
                isDestructive: true,
              );

              if (confirm == true && context.mounted) {
                await authController.signOut(context);
                if (context.mounted) {
                  AppNavigator.toGetStarted();
                }
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.buttonBlue,
        onRefresh: () => _postsController.fetchPosts(refresh: true),
        child: Obx(() {
          if (_postsController.isLoading.value && _postsController.posts.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.buttonBlue),
            );
          }

          return CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      CreatePostBar(onTap: _openCreatePost),
                      const SizedBox(height: 16),
                      _FeedModeToggle(controller: _postsController),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (_postsController.posts.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'No posts yet. Be the first to share something!',
                      style: TextStyles.screenSubtitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final post = _postsController.posts[index];
                        return Obx(() => PostCard(
                              post: post,
                              isLiked: _postsController.isPostLiked(post.id),
                              showShare: true,
                              onLike: () => _postsController.toggleLike(post),
                              onShare: () => _postsController.sharePost(post),
                              onComment: () => AppNavigator.toPostDetail(post),
                              onTap: () => AppNavigator.toPostDetail(post),
                            ));
                      },
                      childCount: _postsController.posts.length,
                    ),
                  ),
                ),
              if (_postsController.isLoadingMore.value)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.buttonBlue,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        }),
      ),
    );
  }
}

class _FeedModeToggle extends StatelessWidget {
  final PostsController controller;

  const _FeedModeToggle({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final mode = controller.feedMode.value;
      return Row(
        children: [
          _FilterChip(
            label: 'Recent',
            isSelected: mode == PostFeedMode.recent,
            onTap: () => controller.switchFeedMode(PostFeedMode.recent),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Trending',
            isSelected: mode == PostFeedMode.trending,
            onTap: () => controller.switchFeedMode(PostFeedMode.trending),
          ),
        ],
      );
    });
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.buttonBlue : AppColors.primary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.buttonBlue : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyles.filterChipText.copyWith(
            color: isSelected ? AppColors.primary : AppColors.black,
          ),
        ),
      ),
    );
  }
}
