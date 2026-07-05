import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'package:dream_catchers_app/core/routes/app_navigator.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/text_styles.dart';
import '../controller/comments_controller.dart';
import '../controller/posts_controller.dart';
import '../model/post_model.dart';
import '../widgets/comment_card.dart';
import '../widgets/post_card.dart';

class PostDetailScreen extends StatefulWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _scrollController = ScrollController();
  final _commentController = TextEditingController();
  late final CommentsController _commentsController;
  late final PostsController _postsController;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('en_short', timeago.EnShortMessages());
    _postsController = Get.find<PostsController>();
    _commentsController = Get.find<CommentsController>();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _commentController.dispose();
    Get.delete<CommentsController>();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _commentsController.loadMoreComments();
    }
  }

  Future<void> _submitComment() async {
    final success = await _commentsController.addComment(
      context,
      _commentController.text,
    );
    if (success && mounted) {
      _commentController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text('Post', style: TextStyles.postsTitle),
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.cardBorder),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: AppColors.black,
            ),
          ),
          onPressed: () => AppNavigator.pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              color: AppColors.buttonBlue,
              onRefresh: () => _commentsController.fetchComments(refresh: true),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Obx(() {
                        final currentPost = _postsController.posts
                                .firstWhereOrNull((p) => p.id == widget.post.id) ??
                            widget.post;

                        return PostCard(
                          post: currentPost,
                          isLiked: _postsController.isPostLiked(currentPost.id),
                          showShare: true,
                          onLike: () => _postsController.toggleLike(currentPost),
                          onShare: () => _postsController.sharePost(currentPost),
                        );
                      }),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
                      child: Text('Comments', style: TextStyles.sectionTitle),
                    ),
                  ),
                  Obx(() {
                    if (_commentsController.isLoading.value &&
                        _commentsController.comments.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.buttonBlue,
                          ),
                        ),
                      );
                    }

                    if (_commentsController.comments.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No comments yet. Be the first to share your thoughts!',
                            style: TextStyles.screenSubtitle,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final comment = _commentsController.comments[index];
                            return CommentCard(comment: comment);
                          },
                          childCount: _commentsController.comments.length,
                        ),
                      ),
                    );
                  }),
                  Obx(() {
                    if (!_commentsController.isLoadingMore.value) {
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    }

                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.buttonBlue,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                    );
                  }),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
          ),
          _CommentInputBar(
            controller: _commentController,
            commentsController: _commentsController,
            onSubmit: _submitComment,
          ),
        ],
      ),
    );
  }
}

class _CommentInputBar extends StatelessWidget {
  final TextEditingController controller;
  final CommentsController commentsController;
  final VoidCallback onSubmit;

  const _CommentInputBar({
    required this.controller,
    required this.commentsController,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSubmit(),
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  hintStyle: TextStyles.createPostHint,
                  filled: true,
                  fillColor: AppColors.scaffoldBackground,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.buttonBlue),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Obx(() {
              final isSubmitting = commentsController.isSubmitting.value;

              return SizedBox(
                height: 48,
                width: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBlue,
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isSubmitting ? null : onSubmit,
                  child: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 20),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
