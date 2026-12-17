import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/app.dart';
import 'package:todo_app/state/theme_controller.dart';
import 'package:todo_app/state/todo_store.dart';

Future<TodoStore> pumpApp(WidgetTester tester, {TodoStore? store}) async {
  SharedPreferences.setMockInitialValues({});
  store ??= TodoStore();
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

FilledButton saveButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.ancestor(of: find.text('Save'), matching: find.byType(FilledButton)),
);

double _rowOpacity(WidgetTester tester, String title) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(title), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('add → mark done → delete with undo → edit', (tester) async {
    final store = await pumpApp(tester);

    // Add with the + button
    await tester.tap(find.byTooltip('Add todo'));
    await tester.pumpAndSettle();
    expect(find.text('New todo'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Buy milk');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);

    // Mark done with the checkbox: title is struck through
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(store.todos.single.done, isTrue);
    final title = tester.widget<DefaultTextStyle>(
      find
          .ancestor(
            of: find.text('Buy milk'),
            matching: find.byType(DefaultTextStyle),
          )
          .first,
    );
    expect(title.style.decoration, TextDecoration.lineThrough);

    // Delete with the delete icon, then Undo
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsNothing);
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('Buy milk'), findsOneWidget);
    expect(store.todos.single.done, isTrue);

    // Edit: tap the todo to open its detail screen
    await tester.tap(find.text('Buy milk'));
    await tester.pumpAndSettle();
    expect(find.text('Edit todo'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Buy oat milk');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Buy oat milk'), findsOneWidget);
    expect(find.text('Buy milk'), findsNothing);
  });

  testWidgets('swipe left also deletes with undo', (tester) async {
    final store = await pumpApp(tester);
    store.add('Swipe me');
    await tester.pumpAndSettle();
    await tester.drag(find.text('Swipe me'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(store.total, 0);
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('Swipe me'), findsOneWidget);
  });

  testWidgets('empty list shows a message and "Add your first todo"', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Your list is empty.'), findsOneWidget);
    await tester.tap(find.text('Add your first todo'));
    await tester.pumpAndSettle();
    expect(find.text('New todo'), findsOneWidget);
  });

  testWidgets('Save is disabled while the title is empty', (tester) async {
    final store = await pumpApp(tester);
    await tester.tap(find.byTooltip('Add todo'));
    await tester.pumpAndSettle();
    expect(saveButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, '   ');
    await tester.pump();
    expect(saveButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, 'Read');
    await tester.pump();
    expect(saveButton(tester).onPressed, isNotNull);
    expect(store.total, 0);
  });

  testWidgets('due date is picked with the date picker and shown in the list', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    await tester.tap(find.byTooltip('Add todo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Pay rent');
    await tester.pump();

    await tester.tap(find.text('Add due date (optional)'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final context = tester.element(find.text('Pay rent'));
    final label =
        'Due ${MaterialLocalizations.of(context).formatMediumDate(today)}';
    expect(find.text(label), findsOneWidget); // on the detail screen

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.todos.single.dueDate, today);
    expect(find.text(label), findsOneWidget); // on the list
  });

  testWidgets('existing todo has a Delete button with undo on the list', (
    tester,
  ) async {
    final store = await pumpApp(tester);
    store.add('Walk dog');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Walk dog'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('My Todos'), findsOneWidget);
    expect(store.total, 0);
    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.text('Walk dog'), findsOneWidget);
  });

  testWidgets('new todo has no Delete button', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Add todo'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlinedButton, 'Delete'), findsNothing);
  });

  testWidgets('a wrong id shows "Todo not found"', (tester) async {
    await pumpApp(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/todo/does-not-exist');
    await tester.pumpAndSettle();
    expect(find.text('Todo not found'), findsOneWidget);
    await tester.tap(find.text('Back to list'));
    await tester.pumpAndSettle();
    expect(find.text('My Todos'), findsOneWidget);
  });

  testWidgets('/todo/:id opens that todo', (tester) async {
    final store = await pumpApp(tester);
    final todo = store.add('Deep link');
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/todo/${todo.id}');
    await tester.pumpAndSettle();
    expect(find.text('Edit todo'), findsOneWidget);
    expect(find.text('Deep link'), findsOneWidget);
  });

  testWidgets('back with unsaved edits asks before discarding', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Add todo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Draft');
    await tester.pump(); // rebuild so PopScope sees the unsaved edit
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('My Todos'), findsOneWidget);
    expect(find.text('Draft'), findsNothing);
  });

  testWidgets('theme toggle switches to dark mode', (tester) async {
    await pumpApp(tester);
    expect(
      Theme.of(tester.element(find.text('My Todos'))).brightness,
      Brightness.light,
    );
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('My Todos'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('only a newly added row plays the entrance animation', (
    tester,
  ) async {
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
