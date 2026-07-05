import 'package:flutter/material.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/text_styles.dart';

class PostInteractionBar extends StatelessWidget {
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final bool isLiked;
  final bool showShare;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  const PostInteractionBar({
    super.key,
    required this.likesCount,
    required this.commentsCount,
    required this.sharesCount,
    this.isLiked = false,
    this.showShare = false,
    this.onLike,
    this.onComment,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _InteractionButton(
          icon: isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
          count: likesCount,
          isActive: isLiked,
          onTap: onLike,
        ),
        const SizedBox(width: 20),
        _InteractionButton(
          icon: Icons.chat_bubble_outline_rounded,
          count: commentsCount,
          onTap: onComment,
        ),
        if (showShare) ...[
          const Spacer(),
          _InteractionButton(
            icon: Icons.share_outlined,
            count: sharesCount,
            onTap: onShare,
          ),
        ],
      ],
    );
  }
}

class _InteractionButton extends StatelessWidget {
  final IconData icon;
  final int count;
  final bool isActive;
  final VoidCallback? onTap;

  const _InteractionButton({
    required this.icon,
    required this.count,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? AppColors.buttonBlue : AppColors.textGray,
            ),
            const SizedBox(width: 6),
            Text(
              _formatCount(count),
              style: TextStyles.postInteractionCount.copyWith(
                color: isActive ? AppColors.buttonBlue : AppColors.textGray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }
}
