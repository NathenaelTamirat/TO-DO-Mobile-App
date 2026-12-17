import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes/app_routes.dart';
import '../state/theme_controller.dart';
import '../state/todo_store.dart';
import '../widgets/theme_sheet.dart';
import '../widgets/todo_tile.dart';

/// Screen 1: the task list.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const fabHeroTag = 'primary-fab';

  void _openDetail(BuildContext context, {String? todoId}) {
    Navigator.of(context)
        .pushNamed(todoId == null ? AppRoutes.newTodo : AppRoutes.todo(todoId));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TodoStore>();
    final visible = store.visible;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todos'),
        actions: [
          const _QuickThemeToggle(),
          IconButton(
            tooltip: 'Appearance',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => showThemeSheet(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: _ProgressHeader(done: store.doneCount, total: store.total),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<TodoFilter>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: TodoFilter.all,
                    label: Text('All ${store.total}'),
                  ),
                  ButtonSegment(
                    value: TodoFilter.active,
                    label: Text('Active ${store.activeCount}'),
                  ),
                  ButtonSegment(
                    value: TodoFilter.done,
                    label: Text('Done ${store.doneCount}'),
                  ),
                ],
                selected: {store.filter},
                onSelectionChanged: (s) => store.setFilter(s.first),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            // Cross-fades between the list and the empty-state message.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: visible.isEmpty
                  ? _EmptyState(
                      key: ValueKey('empty-${store.filter}-${store.total}'),
                      filter: store.filter,
                      hasAnyTodos: store.total > 0,
                      onAdd: () => _openDetail(context),
                    )
                  : ListView(
                      key: const ValueKey('list'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                      // Keyed children: Flutter keeps each row's state with
                      // its task, so only new rows play the entrance animation.
                      children: [
                        for (final todo in visible)
                          Padding(
                            key: ValueKey(todo.id),
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TodoTile(
                              todo: todo,
                              onTap: () =>
                                  _openDetail(context, todoId: todo.id),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: fabHeroTag, // flies into the Save button on the detail screen
        tooltip: 'Add todo',
        onPressed: () => _openDetail(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

/// Sun/moon button that flips between light and dark, with a spin animation.
class _QuickThemeToggle extends StatelessWidget {
  const _QuickThemeToggle();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ThemeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () =>
          controller.setMode(isDark ? ThemeMode.light : ThemeMode.dark),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, anim) => RotationTransition(
          turns: Tween(begin: 0.5, end: 1.0).animate(anim),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: Icon(
          isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          key: ValueKey(isDark),
        ),
      ),
    );
  }
}

/// "3 of 5 done" card with a progress bar that animates to the new value.
class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.done, required this.total});
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : done / total;
    final message = total == 0
        ? 'Nothing planned yet'
        : done == total
        ? 'All done — nice work!'
        : '$done of $total done';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Text(
              message,
              key: ValueKey(message),
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: scheme.onPrimaryContainer.withValues(
                  alpha: 0.12,
                ),
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    super.key,
    required this.filter,
    required this.hasAnyTodos,
    required this.onAdd,
  });
  final TodoFilter filter;
  final bool hasAnyTodos;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, text) = !hasAnyTodos
        ? (Icons.checklist_rounded, 'Your list is empty.')
        : switch (filter) {
            TodoFilter.active => (
              Icons.celebration_outlined,
              'Nothing left to do!',
            ),
            _ => (Icons.hourglass_empty_rounded, 'No finished todos yet.'),
          };
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (!hasAnyTodos) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add your first todo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
