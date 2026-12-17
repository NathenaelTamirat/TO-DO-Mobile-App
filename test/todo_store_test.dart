import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/state/todo_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('add puts newest first and trims input', () {
    final store = TodoStore()
      ..add('first')
      ..add('  second  ');
    expect(store.todos.map((t) => t.title), ['second', 'first']);
  });

  test('toggle, filter and counts', () {
    final store = TodoStore();
    final a = store.add('a');
    store.add('b');
    store.toggle(a.id);

    expect(store.doneCount, 1);
    expect(store.activeCount, 1);
    store.setFilter(TodoFilter.done);
    expect(store.visible.single.title, 'a');
    store.setFilter(TodoFilter.active);
    expect(store.visible.single.title, 'b');
  });

  test('remove then restore puts the task back at the same index', () {
    final store = TodoStore();
    store
      ..add('c')
      ..add('b')
      ..add('a'); // list: a, b, c
    final b = store.todos[1];

    final removed = store.remove(b.id)!;
    expect(store.todos.map((t) => t.title), ['a', 'c']);

    store.restore(removed);
    expect(store.todos.map((t) => t.title), ['a', 'b', 'c']);

    store.restore(removed); // second undo is a no-op
    expect(store.total, 3);
  });

  test('tasks are saved and loaded again', () async {
    TodoStore().add('persist me');
    await Future<void>.delayed(Duration.zero); // let the save finish

    final reloaded = TodoStore();
    await reloaded.load();
    expect(reloaded.todos.single.title, 'persist me');
  });

  test('due date is saved, updated, cleared and persisted', () async {
    final store = TodoStore();
    final due = DateTime(2027, 1, 15);
    final todo = store.add('Pay rent', dueDate: due);
    expect(store.byId(todo.id)!.dueDate, due);

    store.update(todo.id, title: 'Pay rent', dueDate: DateTime(2027, 2, 1));
    expect(store.byId(todo.id)!.dueDate, DateTime(2027, 2, 1));
    await Future<void>.delayed(Duration.zero);
    final reloaded = TodoStore();
    await reloaded.load();
    expect(reloaded.todos.single.dueDate, DateTime(2027, 2, 1));

    store.update(todo.id, title: 'Pay rent'); // no date → cleared
    expect(store.byId(todo.id)!.dueDate, isNull);
  });
}
