import 'package:flutter/foundation.dart';
import '../models/building.dart';
import '../models/comment.dart';
import '../services/api_client.dart';
import '../services/campus_service.dart';

class CampusProvider extends ChangeNotifier {
  final CampusService _service;

  CampusProvider({CampusService? service})
      : _service = service ?? CampusService();

  List<Building> buildings = [];
  bool isLoading = false;
  String? error;

  Future<void> fetchBuildings() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      buildings = await _service.getBuildings();
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load buildings.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Comment>> fetchComments(int buildingId, int classId) {
    return _service.getComments(buildingId, classId);
  }

  Future<void> addComment(
      int buildingId, int classId, String comment) async {
    await _service.addComment(buildingId, classId, comment);
  }
}
