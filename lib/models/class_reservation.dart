class ClassReservation {
  final String date;
  final String startTime;
  final String endTime;
  final String className;

  const ClassReservation({
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.className,
  });

  factory ClassReservation.fromJson(Map<String, dynamic> json) {
    return ClassReservation(
      date: (json['date'] as String?) ?? '',
      startTime: (json['start_time'] as String?) ?? '',
      endTime: (json['end_time'] as String?) ?? '',
      className: (json['class_name'] as String?) ?? '',
    );
  }
}
