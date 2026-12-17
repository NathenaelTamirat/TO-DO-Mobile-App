import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../state/todo_store.dart';
import '../widgets/undo_snackbar.dart';
import 'home_screen.dart';

/// Screen 2: todo detail.
///
/// * `/todo/new`  → [todoId] is null: create a new todo.
/// * `/todo/:id`  → edit that todo, or show "Todo not found" if the id
///   doesn't exist.
class TodoDetailScreen extends StatelessWidget {
  const TodoDetailScreen({super.key, this.todoId});
  final String? todoId;

  @override
  Widget build(BuildContext context) {
    if (todoId == null) return const _TodoForm(existing: null);

    // Look the todo up once when the screen opens; deleting it from this
    // screen pops back to the list, so we don't need to react to changes.
    final todo = context.read<TodoStore>().byId(todoId!);
    if (todo == null) return const _NotFound();
    return _TodoForm(existing: todo);
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text('Todo not found', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () =>
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/', (_) => false),
              child: const Text('Back to list'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodoForm extends StatefulWidget {
  const _TodoForm({required this.existing});
  final Todo? existing;

  @override
  State<_TodoForm> createState() => _TodoFormState();
}

class _TodoFormState extends State<_TodoForm> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  DateTime? _dueDate;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '')
      ..addListener(_rebuild);
    _note = TextEditingController(text: widget.existing?.note ?? '')
      ..addListener(_rebuild);
    _dueDate = widget.existing?.dueDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  // Rebuild on every keystroke so the Save button enables/disables and
  // PopScope knows whether there are unsaved edits.
  void _rebuild() => setState(() {});

  bool get _canSave => _title.text.trim().isNotEmpty;

  bool get _isDirty =>
      _title.text.trim() != (widget.existing?.title ?? '') ||
      _note.text.trim() != (widget.existing?.note ?? '') ||
      _dueDate != widget.existing?.dueDate;

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _dueDate ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(today) ? initial : today,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _save() {
    final store = context.read<TodoStore>();
    if (_isEditing) {
      store.update(
        widget.existing!.id,
        title: _title.text,
        note: _note.text,
        dueDate: _dueDate,
      );
    } else {
      store.add(_title.text, note: _note.text, dueDate: _dueDate);
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    final store = context.read<TodoStore>();
    final removed = store.remove(widget.existing!.id);
    Navigator.of(context).pop();
    // Shown through the app-wide messenger, so it appears on the list screen.
    if (removed != null) showDeletedSnackBar(store, removed);
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits to this todo will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);

    return PopScope(
      // Block back navigation while there are unsaved edits; ask instead.
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit todo' : 'New todo')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _title,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'What needs doing?',
                prefixIcon: Icon(Icons.task_alt_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            Material(
              color: theme.inputDecorationTheme.fillColor,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(
                  _dueDate == null
                      ? 'Add due date (optional)'
                      : 'Due ${localizations.formatMediumDate(_dueDate!)}',
                ),
                onTap: _pickDueDate,
                trailing: _dueDate == null
                    ? null
                    : IconButton(
                        tooltip: 'Remove due date',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _dueDate = null),
                      ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                if (_isEditing) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        side: BorderSide(color: scheme.error),
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  // Same tag as the list's + button, so it flies into Save.
                  child: Hero(
                    tag: HomeScreen.fabHeroTag,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      // Disabled while the title is empty.
                      onPressed: _canSave ? _save : null,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
