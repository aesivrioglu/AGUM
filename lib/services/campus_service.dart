import '../models/building.dart';
import '../models/comment.dart';
import 'api_client.dart';

class CampusService {
  final ApiClient _client;

  CampusService({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<Building>> getBuildings() async {
    final data = await _client.get('/classNumber_BuildingsInfo.php');
    return (data as List)
        .map((e) => Building.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Comment>> getComments(int buildingId, int classId) async {
    final data = await _client.get('/GetComments.php', params: {
      'buildingId': buildingId.toString(),
      'classId': classId.toString(),
    });
    return (data as List)
        .map((e) => Comment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addComment(
      int buildingId, int classId, String comment) async {
    await _client.post('/AddComment.php', body: {
      'buildingId': buildingId.toString(),
      'classId': classId.toString(),
      'comment': comment,
    });
  }
}
