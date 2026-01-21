import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/entities.dart';
import '../../../domain/enums/enums.dart';
import '../../providers/card_detail_provider.dart';
import '../../providers/cards_provider.dart';
import '../../../app/router.dart';

/// Edit card screen for modifying card fields
class EditCardScreen extends ConsumerStatefulWidget {
  final String cardId;

  const EditCardScreen({super.key, required this.cardId});

  @override
  ConsumerState<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends ConsumerState<EditCardScreen> {
  late BusinessCard _card;
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _tagController = TextEditingController();
  bool _isInitialized = false;
  bool _hasChanges = false;

  @override
  void dispose() {
    _notesController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _initializeCard(BusinessCard card) {
    if (!_isInitialized) {
      _card = card;
      _notesController.text = card.notes ?? '';
      _isInitialized = true;
    }
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedCard = _card.copyWith(
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      updatedAt: DateTime.now(),
    );

    await ref.read(cardsProvider.notifier).updateCard(updatedCard);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Card updated')));
      context.goBackOrHome();
    }
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes. Discard them?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cardDetailProvider(widget.cardId));

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && mounted) {
            context.goBackOrHome();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Card'),
          actions: [
            TextButton(
              onPressed: _hasChanges ? _saveChanges : null,
              child: const Text('Save'),
            ),
          ],
        ),
        body: _buildBody(state),
      ),
    );
  }

  Widget _buildBody(CardDetailState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(child: Text('Error: ${state.error}'));
    }

    if (state.card == null) {
      return const Center(child: Text('Card not found'));
    }

    _initializeCard(state.card!);
    return _buildEditForm(context);
  }

  Widget _buildEditForm(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Fields section
          Text(
            'Fields',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          ..._card.fields.map(
            (field) => _EditableFieldTile(
              field: field,
              onChanged: (updatedField) {
                setState(() {
                  _card = _card.updateField(field.id, updatedField);
                });
                _markChanged();
              },
              onDelete: () {
                setState(() {
                  _card = _card.removeField(field.id);
                });
                _markChanged();
              },
              onTypeChanged: (newType) {
                final updatedField = field.copyWith(type: newType);
                setState(() {
                  _card = _card.updateField(field.id, updatedField);
                });
                _markChanged();
              },
            ),
          ),

          // Add field button
          OutlinedButton.icon(
            onPressed: _showAddFieldDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Field'),
          ),

          const SizedBox(height: 32),

          // Notes section
          Text(
            'Notes',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Add notes about this contact...',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => _markChanged(),
          ),

          const SizedBox(height: 32),

          // Tags section
          Text(
            'Tags',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._card.tags.map(
                (tag) => InputChip(
                  label: Text(tag),
                  onDeleted: () {
                    setState(() {
                      final newTags = List<String>.from(_card.tags)
                        ..remove(tag);
                      _card = _card.copyWith(tags: newTags);
                    });
                    _markChanged();
                  },
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: const Text('Add tag'),
                onPressed: _showAddTagDialog,
              ),
            ],
          ),

          const SizedBox(height: 48),

          // Danger zone
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.errorContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.error.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Danger Zone',
                  style: textTheme.titleSmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Deleting a card is permanent and cannot be undone.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete Card'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showAddFieldDialog() {
    final valueController = TextEditingController();
    FieldType selectedType = FieldType.unknown;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Field'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<FieldType>(
                initialValue: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Field Type',
                  border: OutlineInputBorder(),
                ),
                items: FieldType.values.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type.label));
                }).toList(),
                onChanged: (value) {
                  setDialogState(() => selectedType = value!);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: valueController,
                decoration: const InputDecoration(
                  labelText: 'Value',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (valueController.text.isNotEmpty) {
                  final newField = CardField(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    type: selectedType,
                    value: valueController.text,
                    normalizedValue: valueController.text.trim(),
                    source: CardSide.front,
                    confidence: 1.0, // Manual entry = full confidence
                  );
                  setState(() {
                    _card = _card.addField(newField);
                  });
                  _markChanged();
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTagDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Tag'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter tag name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  final newTags = List<String>.from(_card.tags)
                    ..add(controller.text.trim());
                  _card = _card.copyWith(tags: newTags);
                });
                _markChanged();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Card?'),
        content: const Text(
          'This will permanently delete the card and all its data. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(cardsProvider.notifier).deleteCard(widget.cardId);
      if (mounted) {
        context.goBackOrHome();
      }
    }
  }
}

/// Editable field tile widget
class _EditableFieldTile extends StatefulWidget {
  final CardField field;
  final ValueChanged<CardField> onChanged;
  final VoidCallback onDelete;
  final ValueChanged<FieldType> onTypeChanged;

  const _EditableFieldTile({
    required this.field,
    required this.onChanged,
    required this.onDelete,
    required this.onTypeChanged,
  });

  @override
  State<_EditableFieldTile> createState() => _EditableFieldTileState();
}

class _EditableFieldTileState extends State<_EditableFieldTile> {
  late TextEditingController _controller;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.field.value);
  }

  @override
  void didUpdateWidget(covariant _EditableFieldTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.field.value != widget.field.value) {
      _controller.text = widget.field.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _saveEdit() {
    if (_controller.text.isNotEmpty) {
      widget.onChanged(widget.field.copyWith(value: _controller.text));
    }
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type selector and actions
            Row(
              children: [
                // Type dropdown
                Expanded(
                  child: DropdownButton<FieldType>(
                    value: widget.field.type,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                    ),
                    icon: Icon(
                      Icons.arrow_drop_down,
                      color: colorScheme.primary,
                    ),
                    items: FieldType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(
                              _getIconForType(type),
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(type.label),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.onTypeChanged(value);
                      }
                    },
                  ),
                ),
                // Delete button
                IconButton(
                  icon: Icon(Icons.delete_outline, color: colorScheme.error),
                  onPressed: widget.onDelete,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Value field
            if (_isEditing)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onSubmitted: (_) => _saveEdit(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: _saveEdit,
                    color: colorScheme.primary,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.text = widget.field.value;
                      setState(() => _isEditing = false);
                    },
                  ),
                ],
              )
            else
              InkWell(
                onTap: () => setState(() => _isEditing = true),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.field.value,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      Icon(
                        Icons.edit,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),

            // Confidence indicator
            if (widget.field.confidence < 0.7) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.warning_amber, size: 12, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text(
                    'Low confidence (${(widget.field.confidence * 100).round()}%)',
                    style: textTheme.labelSmall?.copyWith(color: Colors.orange),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(FieldType type) {
    switch (type) {
      case FieldType.name:
        return Icons.person;
      case FieldType.company:
        return Icons.business;
      case FieldType.jobTitle:
        return Icons.work;
      case FieldType.email:
        return Icons.email;
      case FieldType.phone:
        return Icons.phone;
      case FieldType.website:
        return Icons.language;
      case FieldType.social:
        return Icons.share;
      case FieldType.address:
        return Icons.location_on;
      case FieldType.unknown:
        return Icons.notes;
    }
  }
}
