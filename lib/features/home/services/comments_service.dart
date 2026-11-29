import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/post_comment.dart';

class CommentsService {
  CommentsService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<PostComment>> getComments(String postId) async {
    final response = await _apiClient.get(
      '/posts/${Uri.encodeComponent(postId)}/comments',
    );
    final data = response['data'];
    final comments = data is Map<String, dynamic> ? data['comments'] : null;
    if (comments is! List) {
      throw const ApiException('The server returned an invalid comments list.');
    }
    try {
      return comments
          .whereType<Map<String, dynamic>>()
          .map(PostComment.fromJson)
          .toList();
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<PostComment> createComment(String postId, String text) async {
    final response = await _apiClient.post(
      '/posts/${Uri.encodeComponent(postId)}/comments',
      body: {'text': text},
    );
    final data = response['data'];
    final comment = data is Map<String, dynamic> ? data['comment'] : null;
    if (comment is! Map<String, dynamic>) {
      throw const ApiException('The server returned an invalid comment.');
    }
    try {
      return PostComment.fromJson(comment);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }
}
