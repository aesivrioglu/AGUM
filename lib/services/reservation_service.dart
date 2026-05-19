import '../models/class_reservation.dart';
import 'api_client.dart';

class ReservationService {
  final ApiClient _client;

  ReservationService({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<String>> getAvailableClasses({
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    final data = await _client.get('/getAvailableClasses.php', params: {
      'date': date,
      'start_time': startTime,
      'end_time': endTime,
    });
    return List<String>.from((data as List).map((e) => e.toString()));
  }

  Future<void> makeReservation({
    required String date,
    required String startTime,
    required String endTime,
    required List<String> classes,
  }) async {
    await _client.put('/updateClassStatus.php', json: {
      'date': date,
      'start_time': startTime,
      'end_time': endTime,
      'classes': classes,
    });
  }

  Future<List<ClassReservation>> getClassStatus(int classId) async {
    final data = await _client.get('/GetClassStatus.php', params: {
      'classId': classId.toString(),
    });
    return (data as List)
        .map((e) => ClassReservation.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
