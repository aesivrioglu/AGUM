import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../services/api_client.dart';
import '../services/events_service.dart';

class EventsProvider extends ChangeNotifier {
  final EventsService _service;

  EventsProvider({EventsService? service})
      : _service = service ?? EventsService();

  List<Event> events = [];
  bool isLoading = false;
  String? error;

  Future<void> fetchEvents() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      events = await _service.getEvents();
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load events.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createEvent({
    required String name,
    required String description,
    required String dateTime,
  }) async {
    if (name.isEmpty || description.isEmpty || dateTime.isEmpty) {
      error = 'All fields are required.';
      notifyListeners();
      return false;
    }

    try {
      await _service.createEvent(
          name: name, description: description, dateTime: dateTime);
      await fetchEvents();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      error = 'Failed to create event.';
      notifyListeners();
      return false;
    }
  }
}
