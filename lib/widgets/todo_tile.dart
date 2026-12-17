import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../state/todo_store.dart';
import 'undo_snackbar.dart';

/// One row in the list: checkbox, title, due date (if set) and a delete icon.
///
/// * Tap the checkbox to mark done / not done (strike-through when done).
/// * Tap the row to open its detail screen.
/// * Tap the delete icon, or swipe left, to delete (with Undo).
/// * Swipe right to toggle done.
class TodoTile extends StatelessWidget {
  const TodoTile({super.key, required this.todo, required this.onTap});

  final Todo todo;
  final VoidCallback onTap;

  void _delete(TodoStore store) {
    final removed = store.remove(todo.id);
    if (removed != null) showDeletedSnackBar(store, removed);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<TodoStore>();
    final scheme = Theme.of(context).colorScheme;

    return _EntranceAnimation(
      child: Dismissible(
        key: ValueKey(todo.id),
        background: _SwipeBackground(
          color: scheme.tertiaryContainer,
          iconColor: scheme.onTertiaryContainer,
          icon: todo.done ? Icons.undo_rounded : Icons.check_rounded,
          alignment: Alignment.centerLeft,
        ),
        secondaryBackground: _SwipeBackground(
          color: scheme.errorContainer,
          iconColor: scheme.onErrorContainer,
          icon: Icons.delete_outline_rounded,
          alignment: Alignment.centerRight,
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            store.toggle(todo.id);
            return false; // keep the row, just toggle it
          }
          return true;
        },
        onDismissed: (_) => _delete(store),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: todo.done
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
                child: Row(
                  children: [
                    Checkbox(
                      value: todo.done,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      semanticLabel: todo.done
                          ? 'Mark as not done'
                          : 'Mark as done',
                      onChanged: (_) => store.toggle(todo.id),
                    ),
                    const SizedBox(width: 4),
                    Expanded(child: _TileText(todo: todo)),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: scheme.onSurfaceVariant,
                      onPressed: () => _delete(store),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TileText extends StatelessWidget {
  const _TileText({required this.todo});
  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = theme.textTheme.titleMedium!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: base.copyWith(
            color: todo.done ? scheme.onSurfaceVariant : scheme.onSurface,
            decoration: todo.done
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            decorationColor: scheme.onSurfaceVariant,
            decorationThickness: 2,
          ),
          child: Text(todo.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        if (todo.note.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            todo.note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        if (todo.dueDate != null) ...[
          const SizedBox(height: 4),
          _DueDate(date: todo.dueDate!, done: todo.done),
        ],
      ],
    );
  }
}

/// "Due 18 Dec 2026", shown in the error colour when overdue and not done.
class _DueDate extends StatelessWidget {
  const _DueDate({required this.date, required this.done});
  final DateTime date;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final overdue =
        !done && date.isBefore(DateTime(now.year, now.month, now.day));
    final color = overdue
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event_outlined, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          'Due ${MaterialLocalizations.of(context).formatMediumDate(date)}',
          style: theme.textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.iconColor,
    required this.icon,
    required this.alignment,
  });

  final Color color;
  final Color iconColor;
  final IconData icon;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: iconColor),
    );
  }
}

/// Fades and slides a row in the first time it is built. Rows are keyed by
/// task id, so only newly added (or restored) tasks play this animation.
class _EntranceAnimation extends StatelessWidget {
  const _EntranceAnimation({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 16),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
