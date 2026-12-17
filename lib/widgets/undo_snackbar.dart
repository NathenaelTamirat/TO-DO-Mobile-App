import 'package:flutter/material.dart';

import '../app.dart';
import '../state/todo_store.dart';

/// Shows "Task deleted · UNDO". Tapping UNDO puts the task back where it was.
void showDeletedSnackBar(TodoStore store, RemovedTodo removed) {
  final messenger = scaffoldMessengerKey.currentState;
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Deleted "${removed.todo.title}"'),
        duration: const Duration(seconds: 4),
        // Snackbars with an action stay open by default in recent Flutter;
        // we want this one to go away by itself after [duration].
        persist: false,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => store.restore(removed),
        ),
      ),
    );
}
