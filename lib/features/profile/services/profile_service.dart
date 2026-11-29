import '../../../core/config/prototype_ids.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/demo_profile.dart';

class ProfileService {
  ProfileService({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<DemoProfile> getDemoProfile() async {
    final response = await _apiClient.get('/users/${PrototypeIds.demoUserId}');
    return _parseProfile(response);
  }

  Future<DemoProfile> updateDemoProfile({
    required String name,
    required String course,
    required String bio,
  }) async {
    final response = await _apiClient.patch(
      '/users/${PrototypeIds.demoUserId}',
      body: {'name': name, 'course': course, 'bio': bio},
    );
    return _parseProfile(response);
  }

  DemoProfile _parseProfile(Map<String, dynamic> response) {
    final data = response['data'];
    final user = data is Map<String, dynamic> ? data['user'] : null;
    if (user is! Map<String, dynamic>) {
      throw const ApiException('The server returned an invalid user profile.');
    }
    try {
      return DemoProfile.fromJson(user);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }
}
