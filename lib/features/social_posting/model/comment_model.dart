class Comment {
  final String id;
  final String postId;
  final String userId;
  final String text;
  final DateTime createdAt;
  final String username;

  const Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.text,
    required this.createdAt,
    required this.username,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    final userDetails = json['user_details'];
    String? username;
    if (userDetails is Map<String, dynamic>) {
      username = userDetails['username'] as String?;
    }

    return Comment(
      id: json['id'] as String,
      postId: json['post_id'] as String,
      userId: json['user_id'] as String,
      text: json['comment'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      username: username ?? 'User',
    );
  }
}
