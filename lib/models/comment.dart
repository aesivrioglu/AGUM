class Comment {
  final String text;
  final DateTime timestamp;

  const Comment({required this.text, required this.timestamp});

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      text: (json['text'] as String?) ?? '',
      timestamp:
          DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
              DateTime.now(),
    );
  }
}
