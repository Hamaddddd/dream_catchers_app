import 'dart:developer' as developer;
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String postMediaBucket = 'post-media';
  static const int maxMediaSizeBytes = 50 * 1024 * 1024; // 50 MB

  final SupabaseClient _client = Supabase.instance.client;

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  bool get hasAuthenticatedSession {
    final session = currentSession;
    final user = currentUser;
    return session != null &&
        user != null &&
        session.accessToken.isNotEmpty;
  }

  bool get isEmailVerified {
    final user = currentUser;
    return user != null && user.emailConfirmedAt != null;
  }

  Future<bool> userDetailsExist() async {
    final userId = currentUser?.id;
    if (userId == null || !hasAuthenticatedSession) {
      return false;
    }

    final response = await _client
        .from('user_details')
        .select('user_id')
        .eq('user_id', userId)
        .maybeSingle();

    return response != null;
  }

  // Insert user details — requires an authenticated session so RLS auth.uid() matches.
  Future<void> insertUserDetails(Map<String, dynamic> data) async {
    final user = currentUser;
    final session = currentSession;
    final payload = Map<String, dynamic>.from(data);

    developer.log(
      'insertUserDetails diagnostics',
      name: 'SupabaseService',
      error: {
        'currentUser': user?.toJson(),
        'currentUser.id': user?.id,
        'currentSessionPresent': session != null,
        'sessionExpiresAt': session?.expiresAt,
        'isEmailVerified': isEmailVerified,
        'payloadBeforeUserId': Map<String, dynamic>.from(payload),
      },
    );

    if (user == null || session == null) {
      throw const AuthException(
        'You must be signed in with a valid session to save your profile. '
        'Please verify your email and sign in first.',
      );
    }

    payload['user_id'] = user.id;

    developer.log(
      'insertUserDetails payload',
      name: 'SupabaseService',
      error: {
        'payload': payload,
        'payloadUserIdMatchesAuth': payload['user_id'] == user.id,
      },
    );

    await _client.from('user_details').insert(payload);
  }

  Future<List<Map<String, dynamic>>> fetchPosts({
    required int page,
    required int limit,
  }) async {
    final from = page * limit;
    final to = from + limit - 1;

    final response = await _client
        .from('posts')
        .select('*, user_details(username)')
        .order('created_at', ascending: false)
        .range(from, to);

    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<List<Map<String, dynamic>>> fetchRecentPostsForTrending({
    int limit = 50,
  }) async {
    final sevenDaysAgo =
        DateTime.now().subtract(const Duration(days: 7)).toIso8601String();

    final response = await _client
        .from('posts')
        .select('*, user_details(username)')
        .gte('created_at', sevenDaysAgo)
        .order('created_at', ascending: false)
        .limit(limit);

    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<Map<String, dynamic>> createPost({
    required String userId,
    String? text,
    String? mediaUrl,
    String? mediaType,
  }) async {
    final response = await _client
        .from('posts')
        .insert({
          'user_id': userId,
          if (text != null && text.isNotEmpty) 'text': text,
          if (mediaUrl != null) 'media_url': mediaUrl,
          if (mediaType != null) 'media_type': mediaType,
        })
        .select('*, user_details(username)')
        .single();

    return Map<String, dynamic>.from(response);
  }

  Future<String> uploadPostMedia({
    required File file,
    required String mediaType,
  }) async {
    final userId = currentUser?.id;
    if (userId == null) {
      throw const AuthException('You must be signed in to upload media.');
    }

    final fileSize = await file.length();
    if (fileSize > maxMediaSizeBytes) {
      throw Exception('File size exceeds the 50 MB limit.');
    }

    final extension = mediaType == 'video' ? 'mp4' : 'jpg';
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';

    await _client.storage.from(postMediaBucket).upload(
          path,
          file,
          fileOptions: FileOptions(
            upsert: false,
            contentType: mediaType == 'video' ? 'video/mp4' : 'image/jpeg',
          ),
        );

    return _client.storage.from(postMediaBucket).getPublicUrl(path);
  }

  Future<void> updatePostLikeCount({
    required String postId,
    required int newCount,
  }) async {
    await _client
        .from('posts')
        .update({'likes_count': newCount})
        .eq('id', postId);
  }

  Future<void> incrementShareCount({
    required String postId,
    required int currentCount,
  }) async {
    await _client
        .from('posts')
        .update({'shares_count': currentCount + 1})
        .eq('id', postId);
  }

  Future<List<Map<String, dynamic>>> fetchComments({
    required String postId,
    required int page,
    required int limit,
  }) async {
    final from = page * limit;
    final to = from + limit - 1;

    final response = await _client
        .from('comments')
        .select('*, user_details(username)')
        .eq('post_id', postId)
        .order('created_at', ascending: false)
        .range(from, to);

    return List<Map<String, dynamic>>.from(response as List);
  }

  Future<Map<String, dynamic>> createComment({
    required String postId,
    required String userId,
    required String comment,
    required int currentCommentsCount,
  }) async {
    final response = await _client
        .from('comments')
        .insert({
          'post_id': postId,
          'user_id': userId,
          'comment': comment,
        })
        .select('*, user_details(username)')
        .single();

    await _client
        .from('posts')
        .update({'comments_count': currentCommentsCount + 1})
        .eq('id', postId);

    return Map<String, dynamic>.from(response);
  }
}