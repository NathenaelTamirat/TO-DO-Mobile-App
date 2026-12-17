/// A single task. Immutable: every change produces a new instance via
/// [copyWith], which keeps state updates predictable.
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.note = '',
    this.dueDate,
    this.done = false,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String note;

  /// Optional due date (date only, no time).
  final DateTime? dueDate;
  final bool done;
  final DateTime createdAt;

  /// [dueDate] is wrapped in a function so callers can tell "leave it as is"
  /// (omit it) apart from "clear it" (`dueDate: () => null`).
  Todo copyWith({
    String? title,
    String? note,
    DateTime? Function()? dueDate,
    bool? done,
  }) => Todo(
    id: id,
    title: title ?? this.title,
    note: note ?? this.note,
    dueDate: dueDate != null ? dueDate() : this.dueDate,
    done: done ?? this.done,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'dueDate': dueDate?.toIso8601String(),
    'done': done,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'] as String,
    title: json['title'] as String,
    note: (json['note'] as String?) ?? '',
    dueDate: json['dueDate'] == null
        ? null
        : DateTime.parse(json['dueDate'] as String),
    done: (json['done'] as bool?) ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
