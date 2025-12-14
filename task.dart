import 'dart:convert';

class Task {
  final String id;
  String title;
  bool done;
  DateTime? due;

  Task({
    required this.id,
    required this.title,
    this.done = false,
    this.due,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'done': done,
        'due': due?.toIso8601String(),
      };

  factory Task.fromMap(Map<String, dynamic> m) => Task(
        id: m['id'] as String,
        title: m['title'] as String,
        done: m['done'] as bool? ?? false,
        due: m['due'] != null ? DateTime.parse(m['due'] as String) : null,
      );

  String toJson() => jsonEncode(toMap());
  factory Task.fromJson(String s) => Task.fromMap(jsonDecode(s));
}
