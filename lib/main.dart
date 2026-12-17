import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/theme_controller.dart';
import 'state/todo_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved tasks and theme before the first frame so the app
  // doesn't flash default values on start-up.
  final todos = TodoStore();
  final theme = ThemeController();
  await Future.wait([todos.load(), theme.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: todos),
        ChangeNotifierProvider.value(value: theme),
      ],
      child: const TodoApp(),
    ),
  );
}
