import '../models/event.dart';
import 'api_client.dart';

class EventsService {
  final ApiClient _client;

  EventsService({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<Event>> getEvents() async {
    final data = await _client.get('/get_events.php');
    return (data as List)
        .map((e) => Event.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createEvent({
    required String name,
    required String description,
    required String dateTime,
  }) async {
    await _client.post('/create_event.php', body: {
      'event_name': name,
      'description': description,
      'data_time': dateTime,
    });
  }
}
