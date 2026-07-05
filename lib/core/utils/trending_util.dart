import 'dart:math';

import '../../features/social_posting/model/post_model.dart';

class TrendingUtil {
  /// Weighted engagement score with time decay.
  /// Comments and shares weigh more than likes.
  static double calculateScore(Post post) {
    final hoursSince =
        DateTime.now().difference(post.createdAt).inMinutes / 60.0;
    final engagement = post.likesCount +
        (post.commentsCount * 2) +
        (post.sharesCount * 3);
    return engagement / pow(hoursSince + 2, 1.5);
  }

  static List<Post> sortByTrending(List<Post> posts) {
    final sorted = List<Post>.from(posts);
    sorted.sort((a, b) => calculateScore(b).compareTo(calculateScore(a)));
    return sorted;
  }
}
