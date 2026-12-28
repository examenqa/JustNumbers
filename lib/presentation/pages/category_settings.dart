import 'package:flutter/material.dart';

import '../../application/app_controller.dart';
import '../../data/database.dart';
import '../app.dart';

class CategorySettingsSection extends StatefulWidget {
  const CategorySettingsSection({super.key, required this.controller});
  final AppController controller;

  @override
  State<CategorySettingsSection> createState() =>
      _CategorySettingsSectionState();
}

class _CategorySettingsSectionState extends State<CategorySettingsSection> {
  String kind = 'expense';
  bool open = false;
  bool saving = false;

  Future<void> setHidden(Category category, bool hidden) async {
    setState(() => saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.controller.setCategoryHidden(category.id, hidden);
    } on FormatException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not change this category.')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> edit([Category? category]) => showDialog<void>(
    context: context,
    builder: (_) => _CategoryDialog(
      controller: widget.controller,
      kind: kind,
      category: category,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final items = widget.controller.allCategories
        .where((category) => category.kind == kind)
        .toList();
    return SectionCard(
      title: 'Categories',
      trailing: OutlinedButton(
        onPressed: () => setState(() => open = !open),
        child: Text(open ? 'Done' : 'Edit categories'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Add your own, rename any of them, or hide the ones you don’t use. Existing entries keep their category.',
            style: TextStyle(color: muted),
          ),
          if (open) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (value, label) in const [
                  ('expense', 'Expenses'),
                  ('income', 'Income'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: kind == value,
                    onSelected: (_) => setState(() => kind = value),
                  ),
                FilledButton.icon(
                  onPressed: saving ? null : edit,
                  icon: const Icon(Icons.add),
                  label: const Text('Add category'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final category in items)
              ListTile(
                key: ValueKey(category.id),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  category.name,
                  style: category.hidden ? const TextStyle(color: muted) : null,
                ),
                subtitle: category.hidden ? const Text('Hidden') : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Rename ${category.name}',
                      onPressed: saving ? null : () => edit(category),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: category.hidden
                          ? 'Show ${category.name}'
                          : 'Hide ${category.name}',
                      onPressed: saving
                          ? null
                          : () => setHidden(category, !category.hidden),
                      icon: Icon(
                        category.hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({
    required this.controller,
    required this.kind,
    this.category,
  });
  final AppController controller;
  final String kind;
  final Category? category;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final name = TextEditingController(text: widget.category?.name ?? '');
  bool saving = false;
  String? error;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.controller.saveCategory(
        id: widget.category?.id,
        kind: widget.kind,
        name: name.text,
      );
      if (mounted) Navigator.pop(context);
    } on FormatException catch (exception) {
      if (mounted) setState(() => error = exception.message);
    } catch (_) {
      if (mounted) setState(() => error = 'Could not save this category.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.category != null
          ? 'Rename category'
          : widget.kind == 'income'
          ? 'Add income category'
          : 'Add expense category',
    ),
    content: SizedBox(
      width: 380,
      child: TextField(
        controller: name,
        autofocus: true,
        maxLength: 80,
        decoration: InputDecoration(
          labelText: 'Category name',
          errorText: error,
          errorMaxLines: 3,
        ),
        onSubmitted: (_) => save(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: saving ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: saving ? null : save, child: const Text('Save')),
    ],
  );
}
