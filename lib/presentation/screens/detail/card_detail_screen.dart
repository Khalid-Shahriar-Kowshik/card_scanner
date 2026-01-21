import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

import '../../../domain/entities/entities.dart';
import '../../../domain/enums/enums.dart';
import '../../providers/card_detail_provider.dart';
import '../../providers/cards_provider.dart';
import '../../../app/router.dart';

/// Card detail screen showing all card information
class CardDetailScreen extends ConsumerWidget {
  final String cardId;

  const CardDetailScreen({super.key, required this.cardId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cardDetailProvider(cardId));
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(body: _buildBody(context, ref, state, colorScheme));
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    CardDetailState state,
    ColorScheme colorScheme,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: colorScheme.error),
            const SizedBox(height: 16),
            const Text('Failed to load card'),
            const SizedBox(height: 8),
            Text(
              state.error!,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.goBackOrHome(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    if (state.card == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.credit_card_off,
              size: 64,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const Text('Card not found'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.goBackOrHome(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    final card = state.card!;
    return _CardDetailContent(
      card: card,
      onEdit: () => context.goToEditCard(cardId),
      onDelete: () async {
        final confirm = await _showDeleteConfirmation(context);
        if (confirm == true) {
          await ref.read(cardsProvider.notifier).deleteCard(cardId);
          if (context.mounted) context.goBackOrHome();
        }
      },
      onShare: () => _shareCard(context, card),
      onToggleFavorite: () {
        ref.read(cardsProvider.notifier).toggleFavorite(cardId);
      },
    );
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Card'),
        content: const Text(
          'Are you sure you want to delete this card? This action cannot be undone.',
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
  }

  Future<void> _shareCard(BuildContext context, BusinessCard card) async {
    final text = StringBuffer();
    text.writeln(card.title);
    if (card.subtitle.isNotEmpty) text.writeln(card.subtitle);
    text.writeln();

    for (final field in card.fields) {
      text.writeln('${field.type.label}: ${field.value}');
    }

    await Share.share(text.toString(), subject: 'Business Card: ${card.title}');
  }
}

class _CardDetailContent extends StatefulWidget {
  final BusinessCard card;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final VoidCallback onToggleFavorite;

  const _CardDetailContent({
    required this.card,
    required this.onEdit,
    required this.onDelete,
    required this.onShare,
    required this.onToggleFavorite,
  });

  @override
  State<_CardDetailContent> createState() => _CardDetailContentState();
}

class _CardDetailContentState extends State<_CardDetailContent> {
  int _currentImageIndex = 0;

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

    return CustomScrollView(
      slivers: [
        // App Bar with image
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          stretch: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Image carousel
                PageView.builder(
                  itemCount: _imagePaths.length,
                  onPageChanged: (index) {
                    setState(() => _currentImageIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return Image.file(
                      File(_imagePaths[index]),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: colorScheme.primaryContainer,
                        child: Icon(
                          Icons.credit_card,
                          size: 64,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    );
                  },
                ),
                // Gradient overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 100,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          colorScheme.surface,
                          colorScheme.surface.withOpacity(0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Page indicator
                if (_imagePaths.length > 1)
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Row(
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
                  ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                widget.card.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: widget.card.isFavorite ? colorScheme.error : null,
              ),
              onPressed: widget.onToggleFavorite,
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: widget.onShare,
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    widget.onEdit();
                    break;
                  case 'delete':
                    widget.onDelete();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: colorScheme.error),
                      const SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),

        // Content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  widget.card.title,
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(duration: const Duration(milliseconds: 300)),

                if (widget.card.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.card.subtitle,
                    style: textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ).animate().fadeIn(
                    delay: const Duration(milliseconds: 100),
                    duration: const Duration(milliseconds: 300),
                  ),
                ],

                const SizedBox(height: 24),

                // Quick actions for contact info
                _QuickActions(card: widget.card).animate().fadeIn(
                  delay: const Duration(milliseconds: 200),
                  duration: const Duration(milliseconds: 300),
                ),

                const SizedBox(height: 24),

                // Fields list
                ..._buildFieldSections(context),

                // Notes
                if (widget.card.notes?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 24),
                  _SectionHeader(title: 'Notes', icon: Icons.notes),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest.withOpacity(
                        0.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.card.notes!,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],

                // Tags
                if (widget.card.tags.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SectionHeader(title: 'Tags', icon: Icons.label),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.card.tags.map((tag) {
                      return Chip(
                        label: Text(tag),
                        backgroundColor: colorScheme.secondaryContainer,
                      );
                    }).toList(),
                  ),
                ],

                // Metadata
                const SizedBox(height: 32),
                Text(
                  'Added ${_formatDate(widget.card.createdAt)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (widget.card.updatedAt != widget.card.createdAt)
                  Text(
                    'Updated ${_formatDate(widget.card.updatedAt)}',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),

                const SizedBox(height: 80), // Space for FAB
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildFieldSections(BuildContext context) {
    final groupedFields = <FieldType, List<CardField>>{};
    for (final field in widget.card.fields) {
      groupedFields.putIfAbsent(field.type, () => []).add(field);
    }

    final orderedTypes = [
      FieldType.email,
      FieldType.phone,
      FieldType.website,
      FieldType.social,
      FieldType.address,
    ];

    return orderedTypes.where((type) => groupedFields.containsKey(type)).expand(
      (type) {
        final fields = groupedFields[type]!;
        return [
          _SectionHeader(
            title: _getSectionTitle(type),
            icon: _getIconForType(type),
          ),
          const SizedBox(height: 8),
          ...fields.map((field) => _FieldTile(field: field)),
          const SizedBox(height: 16),
        ];
      },
    ).toList();
  }

  String _getSectionTitle(FieldType type) {
    switch (type) {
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
      default:
        return 'Other';
    }
  }

  IconData _getIconForType(FieldType type) {
    switch (type) {
      case FieldType.email:
        return Icons.email_outlined;
      case FieldType.phone:
        return Icons.phone_outlined;
      case FieldType.website:
        return Icons.language;
      case FieldType.social:
        return Icons.share;
      case FieldType.address:
        return Icons.location_on_outlined;
      default:
        return Icons.info_outline;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'today';
    if (diff.inDays == 1) return 'yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

/// Quick action buttons for contact info
class _QuickActions extends StatelessWidget {
  final BusinessCard card;

  const _QuickActions({required this.card});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final phone = card.primaryPhone;
    final email = card.primaryEmail;

    if (phone == null && email == null) return const SizedBox.shrink();

    return Row(
      children: [
        if (phone != null) ...[
          Expanded(
            child: _ActionButton(
              icon: Icons.phone,
              label: 'Call',
              onTap: () => _launchUrl('tel:$phone'),
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionButton(
              icon: Icons.message,
              label: 'Message',
              onTap: () => _launchUrl('sms:$phone'),
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
        ],
        if (email != null)
          Expanded(
            child: _ActionButton(
              icon: Icons.email,
              label: 'Email',
              onTap: () => _launchUrl('mailto:$email'),
              color: colorScheme.primary,
            ),
          ),
      ],
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(color: color, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FieldTile extends StatelessWidget {
  final CardField field;

  const _FieldTile({required this.field});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _handleTap(context),
        onLongPress: () => _copyToClipboard(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(field.value, style: textTheme.bodyLarge),
                    const SizedBox(height: 2),
                    Text(
                      field.type.label,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(_getActionIcon(), color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getActionIcon() {
    switch (field.type) {
      case FieldType.email:
        return Icons.send;
      case FieldType.phone:
        return Icons.call;
      case FieldType.website:
        return Icons.open_in_new;
      case FieldType.social:
        return Icons.open_in_new;
      case FieldType.address:
        return Icons.map;
      default:
        return Icons.copy;
    }
  }

  Future<void> _handleTap(BuildContext context) async {
    String? url;
    switch (field.type) {
      case FieldType.email:
        url = 'mailto:${field.value}';
        break;
      case FieldType.phone:
        url = 'tel:${field.value}';
        break;
      case FieldType.website:
        url = field.value.startsWith('http')
            ? field.value
            : 'https://${field.value}';
        break;
      case FieldType.address:
        url = 'https://maps.google.com/?q=${Uri.encodeComponent(field.value)}';
        break;
      default:
        _copyToClipboard(context);
        return;
    }

    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: field.value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied: ${field.value}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
