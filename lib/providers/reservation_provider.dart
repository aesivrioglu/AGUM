import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../services/reservation_service.dart';
import '../models/class_reservation.dart';

class ReservationProvider extends ChangeNotifier {
  final ReservationService _service;

  ReservationProvider({ReservationService? service})
      : _service = service ?? ReservationService();

  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  List<String> availableClasses = [];
  List<String> selectedClasses = [];
  List<ClassReservation> classStatus = [];
  bool isLoading = false;
  String? error;

  void setDate(DateTime date) {
    selectedDate = date;
    _clearClassSelection();
  }

  void setStartTime(TimeOfDay time) {
    startTime = time;
    _clearClassSelection();
  }

  void setEndTime(TimeOfDay time) {
    endTime = time;
    _clearClassSelection();
  }

  void toggleClass(String className) {
    if (selectedClasses.contains(className)) {
      selectedClasses.remove(className);
    } else {
      selectedClasses.add(className);
    }
    notifyListeners();
  }

  void _clearClassSelection() {
    availableClasses = [];
    selectedClasses = [];
    notifyListeners();
  }

  bool get canFetch =>
      selectedDate != null && startTime != null && endTime != null;

  bool get canReserve => canFetch && selectedClasses.isNotEmpty;

  Future<void> fetchAvailableClasses() async {
    if (!canFetch) {
      error = 'Please select date, start time, and end time first.';
      notifyListeners();
      return;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      availableClasses = await _service.getAvailableClasses(
        date: _formatDate(selectedDate!),
        startTime: _formatTime(startTime!),
        endTime: _formatTime(endTime!),
      );
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load available classes.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> makeReservation() async {
    if (!canReserve) return false;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await _service.makeReservation(
        date: _formatDate(selectedDate!),
        startTime: _formatTime(startTime!),
        endTime: _formatTime(endTime!),
        classes: List.unmodifiable(selectedClasses),
      );
      return true;
    } on ApiException catch (e) {
      error = e.message;
      return false;
    } catch (_) {
      error = 'Failed to make reservation.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchClassStatus(int classId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      classStatus = await _service.getClassStatus(classId);
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load class status.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  static String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:00';
}
