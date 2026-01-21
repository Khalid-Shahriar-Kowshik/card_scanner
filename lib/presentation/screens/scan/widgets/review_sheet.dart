import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../domain/entities/entities.dart';
import '../../../../domain/enums/enums.dart';

/// Review sheet for extracted card data
class ReviewSheet extends StatefulWidget {
  final BusinessCard card;
  final VoidCallback onSave;
  final VoidCallback onRetake;

  const ReviewSheet({
    super.key,
    required this.card,
    required this.onSave,
    required this.onRetake,
  });

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  late BusinessCard _editedCard;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _editedCard = widget.card;
  }

  List<String> get _imagePaths {
    final paths = <String>[widget.card.frontImage.originalPath];
    if (widget.card.backImage != null) {
      paths.add(widget.card.backImage!.originalPath);
    }
    return paths;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.onSurfaceVariant.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text('Review Card', style: textTheme.headlineSmall),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: widget.onRetake,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retake'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Image preview
              SizedBox(
                height: 160,
                child: PageView.builder(
                  itemCount: _imagePaths.length,
                  onPageChanged: (index) {
                    setState(() => _currentImageIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(_imagePaths[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Page indicator
              if (_imagePaths.length > 1) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_imagePaths.length, (index) {
                    return Container(
                      width: index == _currentImageIndex ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index == _currentImageIndex
                            ? colorScheme.primary
                            : colorScheme.primary.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ],

              const SizedBox(height: 16),

              // Fields list
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Confidence indicator
                    _ConfidenceIndicator(
                      confidence: _editedCard.averageConfidence,
                    ),

                    const SizedBox(height: 16),

                    // Detected languages
                    if (_editedCard.detectedLanguages.isNotEmpty) ...[
                      Text(
                        'Languages Detected',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: _editedCard.detectedLanguages.map((lang) {
                          return Chip(
                            label: Text(lang.displayName),
                            avatar: Text(
                              lang.flag,
                              style: const TextStyle(fontSize: 16),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Fields grouped by type
                    ..._buildFieldGroups(context),

                    SizedBox(height: bottomPadding + 80),
                  ],
                ),
              ),

              // Bottom action bar
              Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: bottomPadding + 16,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: widget.onRetake,
                        child: const Text('Retake'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: widget.onSave,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Card'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().slideY(
          begin: 1,
          end: 0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      },
    );
  }

  List<Widget> _buildFieldGroups(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final groupedFields = <FieldType, List<CardField>>{};
    for (final field in _editedCard.fields) {
      groupedFields.putIfAbsent(field.type, () => []).add(field);
    }

    // Order: Name, Company, JobTitle, Email, Phone, Website, Social, Address, Unknown
    final orderedTypes = [
      FieldType.name,
      FieldType.company,
      FieldType.jobTitle,
      FieldType.email,
      FieldType.phone,
      FieldType.website,
      FieldType.social,
      FieldType.address,
      FieldType.unknown,
    ];

    return orderedTypes.where((type) => groupedFields.containsKey(type)).map((
      type,
    ) {
      final fields = groupedFields[type]!;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getIconForType(type),
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  _getLabelForType(type),
                  style: textTheme.titleSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...fields.map(
              (field) => _FieldItem(
                field: field,
                onEdit: () => _editField(field),
                onDelete: () => _deleteField(field),
              ),
            ),
          ],
        ),
      );
    }).toList();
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

  String _getLabelForType(FieldType type) {
    switch (type) {
      case FieldType.name:
        return 'Name';
      case FieldType.company:
        return 'Company';
      case FieldType.jobTitle:
        return 'Job Title';
      case FieldType.email:
        return 'Email';
      case FieldType.phone:
        return 'Phone';
      case FieldType.website:
        return 'Website';
      case FieldType.social:
        return 'Social Media';
      case FieldType.address:
        return 'Address';
      case FieldType.unknown:
        return 'Other';
    }
  }

  void _editField(CardField field) {
    // TODO: Show edit dialog
  }

  void _deleteField(CardField field) {
    setState(() {
      _editedCard = _editedCard.removeField(field.id);
    });
  }
}

class _ConfidenceIndicator extends StatelessWidget {
  final double confidence;

  const _ConfidenceIndicator({required this.confidence});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final percentage = (confidence * 100).round();

    Color getColor() {
      if (confidence >= 0.8) return Colors.green;
      if (confidence >= 0.6) return Colors.orange;
      return colorScheme.error;
    }

    String getMessage() {
      if (confidence >= 0.8) return 'High confidence extraction';
      if (confidence >= 0.6) return 'Some fields may need review';
      return 'Low confidence - please review fields';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: getColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: getColor().withOpacity(0.3)),
      ),
      child: Row(
        children: [
          CircularProgressIndicator(
            value: confidence,
            strokeWidth: 3,
            backgroundColor: getColor().withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(getColor()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$percentage% Confidence',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: getColor(),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  getMessage(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldItem extends StatelessWidget {
  final CardField field;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _FieldItem({
    required this.field,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: field.confidence < 0.7
            ? Border.all(color: Colors.orange.withOpacity(0.5))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(field.value, style: textTheme.bodyMedium),
                if (field.confidence < 0.7) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.warning_amber, size: 12, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text(
                        'Low confidence (${(field.confidence * 100).round()}%)',
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 18),
            onPressed: onEdit,
            visualDensity: VisualDensity.compact,
            color: colorScheme.onSurfaceVariant,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18),
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            color: colorScheme.error,
          ),
        ],
      ),
    );
  }
}
