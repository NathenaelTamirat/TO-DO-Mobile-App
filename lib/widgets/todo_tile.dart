import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../state/todo_store.dart';
import 'undo_snackbar.dart';

/// One row in the list.
///
/// * Tap the circle to mark done / not done (animated check + strike-through).
/// * Tap the row to edit.
/// * Swipe left to delete (with Undo), swipe right to toggle done.
class TodoTile extends StatelessWidget {
  const TodoTile({super.key, required this.todo, required this.onTap});

  final Todo todo;
  final VoidCallback onTap;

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
        onDismissed: (_) {
          final removed = store.remove(todo.id);
          if (removed != null) showDeletedSnackBar(store, removed);
        },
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
                padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
                child: Row(
                  children: [
                    _AnimatedCheck(
                      done: todo.done,
                      onTap: () => store.toggle(todo.id),
                    ),
                    const SizedBox(width: 4),
                    Expanded(child: _TileText(todo: todo)),
                    Icon(Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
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
            decoration:
                todo.done ? TextDecoration.lineThrough : TextDecoration.none,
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
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// Round checkbox that fills with colour and pops the tick in with a
/// scale + rotation animation.
class _AnimatedCheck extends StatelessWidget {
  const _AnimatedCheck({required this.done, required this.onTap});
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      checked: done,
      button: true,
      label: done ? 'Mark as not done' : 'Mark as done',
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? scheme.primary : Colors.transparent,
              border: Border.all(
                color: done ? scheme.primary : scheme.outline,
                width: 2,
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
                child: RotationTransition(
                  turns: Tween(begin: -0.15, end: 0.0).animate(anim),
                  child: child,
                ),
              ),
              child: done
                  ? Icon(Icons.check_rounded,
                      key: const ValueKey('on'),
                      size: 18,
                      color: scheme.onPrimary)
                  : const SizedBox.shrink(key: ValueKey('off')),
            ),
          ),
        ),
      ),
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
