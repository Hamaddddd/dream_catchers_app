import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:video_player/video_player.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/text_styles.dart';
import '../model/post_model.dart';
import 'post_interaction_bar.dart';
import 'user_avatar.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final bool isLiked;
  final bool showShare;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onTap;

  const PostCard({
    super.key,
    required this.post,
    this.isLiked = false,
    this.showShare = false,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PostHeader(
              username: post.username ?? 'User',
              createdAt: post.createdAt,
            ),
            if (post.text != null && post.text!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                post.text!,
                style: TextStyles.postBody,
                maxLines: showShare ? null : 4,
                overflow: showShare ? null : TextOverflow.ellipsis,
              ),
            ],
            if (post.hasMedia) ...[
              const SizedBox(height: 12),
              _PostMedia(post: post),
            ],
            const SizedBox(height: 12),
            PostInteractionBar(
              likesCount: post.likesCount,
              commentsCount: post.commentsCount,
              sharesCount: post.sharesCount,
              isLiked: isLiked,
              showShare: showShare,
              onLike: onLike,
              onComment: onComment,
              onShare: onShare,
            ),
          ],
        ),
      ),
    );
  }
}

class _PostHeader extends StatelessWidget {
  final String username;
  final DateTime createdAt;

  const _PostHeader({
    required this.username,
    required this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        UserAvatar(username: username),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(username, style: TextStyles.postUsername),
              Text(
                timeago.format(createdAt, locale: 'en_short'),
                style: TextStyles.postTimestamp,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PostMedia extends StatelessWidget {
  final Post post;

  const _PostMedia({required this.post});

  @override
  Widget build(BuildContext context) {
    if (post.isVideo) {
      return _VideoThumbnail(url: post.mediaUrl!);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        imageUrl: post.mediaUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 200,
        placeholder: (_, __) => Container(
          height: 200,
          color: AppColors.scaffoldBackground,
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.buttonBlue,
              strokeWidth: 2,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          height: 200,
          color: AppColors.scaffoldBackground,
          child: const Icon(Icons.broken_image_outlined, color: AppColors.textGray),
        ),
      ),
    );
  }
}

class _VideoThumbnail extends StatefulWidget {
  final String url;

  const _VideoThumbnail({required this.url});

  @override
  State<_VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<_VideoThumbnail> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    await controller.initialize();
    if (mounted) {
      setState(() {
        _controller = controller;
        _initialized = true;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_initialized && _controller != null)
              SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                ),
              )
            else
              Container(color: AppColors.scaffoldBackground),
            if (!_initialized)
              const CircularProgressIndicator(
                color: AppColors.buttonBlue,
                strokeWidth: 2,
              )
            else
              GestureDetector(
                onTap: () {
                  setState(() {
                    _controller!.value.isPlaying
                        ? _controller!.pause()
                        : _controller!.play();
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _controller!.value.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
