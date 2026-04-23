import 'package:flutter/material.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/models/agenda_item.dart';

class AgendaItemCard extends StatelessWidget {
  const AgendaItemCard({super.key, required this.item});

  final AgendaItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                _TypeBadge(typeLabel: item.type),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule_outlined, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _dateRange(l10n, item.startsAt, item.endsAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            if ((item.classroom ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.class_outlined, size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    item.classroom!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
            if ((item.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                item.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _dateRange(AppLocalizations l10n, DateTime? start, DateTime? end) {
    String fmt(DateTime? value) {
      if (value == null) {
        return l10n.datePending;
      }
      final dd = value.day.toString().padLeft(2, '0');
      final mm = value.month.toString().padLeft(2, '0');
      final yyyy = value.year.toString();
      final hh = value.hour.toString().padLeft(2, '0');
      final min = value.minute.toString().padLeft(2, '0');

      return '$dd/$mm/$yyyy $hh:$min';
    }

    if (start == null && end == null) {
      return l10n.datePending;
    }
    if (end == null) {
      return fmt(start);
    }

    return '${fmt(start)} - ${fmt(end)}';
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.typeLabel});

  final String typeLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        typeLabel.isEmpty ? l10n.agenda : l10n.backendText(typeLabel),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
