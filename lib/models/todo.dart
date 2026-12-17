/// A single task. Immutable: every change produces a new instance via
/// [copyWith], which keeps state updates predictable.
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.done = false,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String note;
  final bool done;
  final DateTime createdAt;

  Todo copyWith({String? title, String? note, bool? done}) => Todo(
        id: id,
        title: title ?? this.title,
        note: note ?? this.note,
        done: done ?? this.done,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'done': done,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'] as String,
        title: json['title'] as String,
        note: (json['note'] as String?) ?? '',
        done: (json['done'] as bool?) ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
