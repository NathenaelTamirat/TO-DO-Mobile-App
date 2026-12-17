import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

enum TodoFilter { all, active, done }

/// What [TodoStore.remove] hands back so the deletion can be undone:
/// the task itself and the position it had in the list.
typedef RemovedTodo = ({Todo todo, int index});

/// Single source of truth for the task list.
///
/// Widgets read from it with `context.watch<TodoStore>()` and call its
/// methods to change it; every change calls [notifyListeners] so the UI
/// rebuilds, and is saved to disk so tasks survive an app restart.
class TodoStore extends ChangeNotifier {
  static const _storageKey = 'todos_v1';

  final List<Todo> _todos = [];
  TodoFilter _filter = TodoFilter.all;
  int _idCounter = 0;

  List<Todo> get todos => List.unmodifiable(_todos);
  TodoFilter get filter => _filter;

  List<Todo> get visible => switch (_filter) {
    TodoFilter.all => List.unmodifiable(_todos),
    TodoFilter.active => _todos.where((t) => !t.done).toList(),
    TodoFilter.done => _todos.where((t) => t.done).toList(),
  };

  int get total => _todos.length;
  int get doneCount => _todos.where((t) => t.done).length;
  int get activeCount => total - doneCount;

  Todo? byId(String id) {
    for (final t in _todos) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    _todos
      ..clear()
      ..addAll(list.map(Todo.fromJson));
    notifyListeners();
  }

  void setFilter(TodoFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    notifyListeners();
  }

  Todo add(String title, {String note = '', DateTime? dueDate}) {
    final todo = Todo(
      id: '${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
      title: title.trim(),
      note: note.trim(),
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
    _todos.insert(0, todo); // newest first
    _commit();
    return todo;
  }

  void update(
    String id, {
    required String title,
    String note = '',
    DateTime? dueDate,
  }) {
    final i = _todos.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _todos[i] = _todos[i].copyWith(
      title: title.trim(),
      note: note.trim(),
      dueDate: () => dueDate,
    );
    _commit();
  }

  void toggle(String id) {
    final i = _todos.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _todos[i] = _todos[i].copyWith(done: !_todos[i].done);
    _commit();
  }

  /// Removes a task and returns what is needed to put it back with [restore].
  RemovedTodo? remove(String id) {
    final i = _todos.indexWhere((t) => t.id == id);
    if (i == -1) return null;
    final todo = _todos.removeAt(i);
    _commit();
    return (todo: todo, index: i);
  }

  /// Undo for [remove]: puts the task back at its original position.
  void restore(RemovedTodo removed) {
    if (byId(removed.todo.id) != null) return; // already restored
    final index = removed.index.clamp(0, _todos.length);
    _todos.insert(index, removed.todo);
    _commit();
  }

  void _commit() {
    notifyListeners();
    _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_todos.map((t) => t.toJson()).toList()),
    );
  }
}
