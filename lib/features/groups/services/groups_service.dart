import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/campus_group.dart';

class GroupsService {
  GroupsService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<CampusGroup>> getGroups() async {
    final response = await _apiClient.get('/groups');
    final data = response['data'];
    final groups = data is Map<String, dynamic> ? data['groups'] : null;
    if (groups is! List) {
      throw const ApiException('The server returned an invalid groups list.');
    }
    try {
      return groups
          .whereType<Map<String, dynamic>>()
          .map(CampusGroup.fromJson)
          .toList();
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<CampusGroup> createGroup(GroupDraft draft) async {
    final response = await _apiClient.post('/groups', body: draft.toJson());
    final data = response['data'];
    final group = data is Map<String, dynamic> ? data['group'] : null;
    if (group is! Map<String, dynamic>) {
      throw const ApiException('The server returned an invalid group.');
    }
    try {
      return CampusGroup.fromJson(group);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<CampusGroup> getGroup(String groupId) async {
    final response = await _apiClient.get(
      '/groups/${Uri.encodeComponent(groupId)}',
    );
    final data = response['data'];
    final group = data is Map<String, dynamic> ? data['group'] : null;
    if (group is! Map<String, dynamic>) {
      throw const ApiException('The server returned an invalid group.');
    }
    try {
      return CampusGroup.fromJson(group);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }
}
