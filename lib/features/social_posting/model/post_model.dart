class Post {
  final String id;
  final String userId;
  final String? text;
  final String? mediaUrl;
  final String? mediaType;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final DateTime createdAt;
  final String? username;

  const Post({
    required this.id,
    required this.userId,
    this.text,
    this.mediaUrl,
    this.mediaType,
    required this.likesCount,
    required this.commentsCount,
    required this.sharesCount,
    required this.createdAt,
    this.username,
  });

  bool get hasMedia => mediaUrl != null && mediaUrl!.isNotEmpty;
  bool get isImage => mediaType == 'image';
  bool get isVideo => mediaType == 'video';

  Post copyWith({
    String? id,
    String? userId,
    String? text,
    String? mediaUrl,
    String? mediaType,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    DateTime? createdAt,
    String? username,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      text: text ?? this.text,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      createdAt: createdAt ?? this.createdAt,
      username: username ?? this.username,
    );
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    final userDetails = json['user_details'];
    String? username;
    if (userDetails is Map<String, dynamic>) {
      username = userDetails['username'] as String?;
    }

    return Post(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      text: json['text'] as String?,
      mediaUrl: json['media_url'] as String?,
      mediaType: json['media_type'] as String?,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (json['comments_count'] as num?)?.toInt() ?? 0,
      sharesCount: (json['shares_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      username: username,
    );
  }

  Map<String, dynamic> toInsertJson({
    required String userId,
    String? text,
    String? mediaUrl,
    String? mediaType,
  }) {
    return {
      'user_id': userId,
      'text': text,
      'media_url': mediaUrl,
      'media_type': mediaType,
    };
  }
}
