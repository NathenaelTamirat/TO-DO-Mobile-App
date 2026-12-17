import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/app.dart';
import 'package:todo_app/state/theme_controller.dart';
import 'package:todo_app/state/todo_store.dart';

Future<TodoStore> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final store = TodoStore();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      child: const TodoApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('add → mark done → delete with undo → edit', (tester) async {
    final store = await pumpApp(tester);
    expect(find.textContaining('No tasks yet'), findsOneWidget);

    // Add
    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    expect(find.text('New task'), findsOneWidget); // edit screen title
    await tester.enterText(find.byType(TextFormField).first, 'Buy milk');
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('0 of 1 done'), findsOneWidget);

    // Mark done
    await tester.tap(find.bySemanticsLabel('Mark as done'));
    await tester.pumpAndSettle();
    expect(store.todos.single.done, isTrue);
    expect(find.text('All done — nice work!'), findsOneWidget);

    // Delete by swiping left, then Undo
    await tester.drag(find.text('Buy milk'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    expect(store.total, 0);
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(store.todos.single.done, isTrue);

    // Edit
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Buy oat milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Buy oat milk'), findsOneWidget);
    expect(find.text('Buy milk'), findsNothing);
  });

  testWidgets('empty title is rejected', (tester) async {
    final store = await pumpApp(tester);
    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a title'), findsOneWidget);
    expect(store.total, 0);
  });

  testWidgets('back with unsaved edits asks before discarding', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('New task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Draft');
    await tester.pump(); // rebuild so PopScope sees the unsaved edit
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Draft'), findsNothing);
  });

  testWidgets('delete from edit screen shows undo on home', (tester) async {
    final store = await pumpApp(tester);
    store.add('Walk dog');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Walk dog'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('My Tasks'), findsOneWidget);
    expect(store.total, 0);
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('Walk dog'), findsOneWidget);
  });

  testWidgets('theme toggle switches to dark mode', (tester) async {
    await pumpApp(tester);
    final context = tester.element(find.text('My Tasks'));
    expect(Theme.of(context).brightness, Brightness.light);
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('My Tasks'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('only a newly added row plays the entrance animation',
      (tester) async {
    final store = await pumpApp(tester);
    store.add('Old');
    await tester.pumpAndSettle();
    store.add('New');
    await tester.pump(const Duration(milliseconds: 50)); // mid-animation
    expect(_rowOpacity(tester, 'Old'), 1.0);
    expect(_rowOpacity(tester, 'New'), lessThan(1.0));
    await tester.pumpAndSettle();
    expect(_rowOpacity(tester, 'New'), 1.0);
  });
}

double _rowOpacity(WidgetTester tester, String title) => tester
    .widget<Opacity>(
        find.ancestor(of: find.text(title), matching: find.byType(Opacity)).first)
    .opacity;
