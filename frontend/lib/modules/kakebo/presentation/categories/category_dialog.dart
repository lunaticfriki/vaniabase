import 'package:core/modules/kakebo/domain/value_objects/category_kind.dart';
import 'package:flutter/material.dart';
import 'package:frontend/modules/kakebo/application/category/movement_category_read_model.dart';

typedef CategoryDialogSave =
    Future<void> Function({required String name, required CategoryKind kind});

String categoryKindLabelUtil(CategoryKind kind) => switch (kind) {
  CategoryKind.income => 'Income',
  CategoryKind.expense => 'Expense',
};

Future<bool> showCategoryDialog(
  BuildContext context, {
  required CategoryDialogSave onSave,
  MovementCategoryReadModel? category,
  CategoryKind initialKind = CategoryKind.expense,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => _CategoryDialog(
      category: category,
      initialKind: category?.kind ?? initialKind,
      onSave: onSave,
    ),
  );
  return saved ?? false;
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({
    required this.category,
    required this.initialKind,
    required this.onSave,
  });

  final MovementCategoryReadModel? category;
  final CategoryKind initialKind;
  final CategoryDialogSave onSave;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final TextEditingController _name;
  late CategoryKind _kind;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name ?? '');
    _kind = widget.initialKind;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(name: _name.text, kind: _kind);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error;
    final isNew = widget.category == null;
    return AlertDialog(
      title: Text(isNew ? 'New category' : 'Rename category'),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isNew) ...[
              SegmentedButton<CategoryKind>(
                key: const ValueKey('category-dialog-kind'),
                showSelectedIcon: false,
                segments: [
                  for (final kind in [
                    CategoryKind.expense,
                    CategoryKind.income,
                  ])
                    ButtonSegment(
                      value: kind,
                      label: Text(
                        categoryKindLabelUtil(kind),
                        key: ValueKey('category-kind-${kind.name}'),
                      ),
                    ),
                ],
                selected: {_kind},
                onSelectionChanged: (selection) =>
                    setState(() => _kind = selection.first),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              key: const ValueKey('category-dialog-name'),
              controller: _name,
              autofocus: true,
              maxLength: 50,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
            ),
            if (error != null)
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('category-dialog-save'),
          onPressed: _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
