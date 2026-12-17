import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/todo_store.dart';
import '../widgets/undo_snackbar.dart';
import 'home_screen.dart';

/// Screen 2: add a new task (todoId == null) or edit an existing one.
class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.todoId});
  final String? todoId;

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _note;
  late final String _initialTitle;
  late final String _initialNote;
  late final bool _isEditing;

  @override
  void initState() {
    super.initState();
    final existing = widget.todoId == null
        ? null
        : context.read<TodoStore>().byId(widget.todoId!);
    _isEditing = existing != null;
    _initialTitle = existing?.title ?? '';
    _initialNote = existing?.note ?? '';
    _title = TextEditingController(text: _initialTitle)
      ..addListener(_onChanged);
    _note = TextEditingController(text: _initialNote)..addListener(_onChanged);
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _isDirty =>
      _title.text.trim() != _initialTitle || _note.text.trim() != _initialNote;

  void _onChanged() => setState(() {}); // refresh canPop for PopScope

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final store = context.read<TodoStore>();
    if (_isEditing) {
      store.update(widget.todoId!, title: _title.text, note: _note.text);
    } else {
      store.add(_title.text, note: _note.text);
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    final store = context.read<TodoStore>();
    final removed = store.remove(widget.todoId!);
    Navigator.of(context).pop();
    // Shown through the app-wide messenger, so it appears on the home screen.
    if (removed != null) showDeletedSnackBar(store, removed);
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits to this task will be lost.'),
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
    return PopScope(
      // Block back navigation while there are unsaved edits; ask instead.
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit task' : 'New task'),
          actions: [
            if (_isEditing)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: _delete,
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            children: [
              TextFormField(
                controller: _title,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'What needs doing?',
                  prefixIcon: Icon(Icons.task_alt_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter a title'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: HomeScreen.fabHeroTag,
          onPressed: _save,
          icon: const Icon(Icons.check_rounded),
          label: Text(_isEditing ? 'Save' : 'Add task'),
        ),
      ),
    );
  }
}
