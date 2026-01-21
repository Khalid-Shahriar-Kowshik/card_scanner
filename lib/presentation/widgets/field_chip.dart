import 'package:flutter/material.dart';
import '../../domain/enums/enums.dart';

/// A chip widget for displaying field types
class FieldChip extends StatelessWidget {
  final FieldType type;
  final VoidCallback? onTap;
  final bool selected;

  const FieldChip({
    super.key,
    required this.type,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Text(type.label),
      selected: selected,
      onSelected: onTap != null ? (_) => onTap!() : null,
      avatar: Icon(
        _getIconForType(type),
        size: 18,
        color: selected
            ? colorScheme.onSecondaryContainer
            : colorScheme.onSurfaceVariant,
      ),
      backgroundColor: colorScheme.surfaceContainerHighest,
      selectedColor: colorScheme.secondaryContainer,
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

/// Extension to add display properties to FieldType
extension FieldTypeExtension on FieldType {
  IconData get icon {
    switch (this) {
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

  Color getColor(ColorScheme colorScheme) {
    switch (this) {
      case FieldType.name:
        return colorScheme.primary;
      case FieldType.company:
        return colorScheme.tertiary;
      case FieldType.jobTitle:
        return colorScheme.secondary;
      case FieldType.email:
        return Colors.blue;
      case FieldType.phone:
        return Colors.green;
      case FieldType.website:
        return Colors.purple;
      case FieldType.social:
        return Colors.pink;
      case FieldType.address:
        return Colors.orange;
      case FieldType.unknown:
        return colorScheme.onSurfaceVariant;
    }
  }
}
