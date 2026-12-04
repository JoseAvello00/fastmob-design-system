import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import 'price_text.dart';

/// One charging station ("eletroposto") in a list: name, address, distance,
/// price per kWh with the driver's discount, and a partner badge.
///
/// Takes ready values: the design system does not compute discounts.
class ChargingStationTile extends StatelessWidget {
  const ChargingStationTile({
    required this.name,
    required this.address,
    required this.distance,
    required this.pricePerKwhCents,
    required this.discountPercent,
    super.key,
    this.connector,
    this.isPartner = false,
    this.isHere = false,
    this.onTap,
  });

  final String name;
  final String address;

  /// Already formatted ("1,2 km").
  final String distance;

  /// Price before the discount.
  final int pricePerKwhCents;

  /// 0 to 100.
  final int discountPercent;

  /// "CCS2 · 60 kW".
  final String? connector;
  final bool isPartner;

  /// The driver is checked in here.
  final bool isHere;
  final VoidCallback? onTap;

  int get discountedCents =>
      (pricePerKwhCents * (100 - discountPercent) / 100).round();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final muted = semantic.muted;

    return Semantics(
      button: onTap != null,
      excludeSemantics: true,
      label:
          '$name, $distance, ${PriceText.format(discountedCents)} por kWh, '
          '$discountPercent% de desconto${isPartner ? ', parceiro' : ''}',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(
              color: isHere ? scheme.primary : scheme.outline,
              width: isHere ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: semantic.success.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.ev_station_rounded, color: semantic.success),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$distance · $address',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (connector != null || isPartner || isHere) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        children: [
                          if (isHere)
                            _Tag(
                              label: 'Você está aqui',
                              color: scheme.primary,
                            ),
                          if (isPartner)
                            _Tag(label: 'Parceiro', color: semantic.success),
                          if (connector != null)
                            Text(
                              connector!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${PriceText.format(discountedCents)}/kWh',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: semantic.success,
                    ),
                  ),
                  if (discountPercent > 0)
                    Text(
                      '-$discountPercent%',
                      key: const Key('station_discount'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs + AppSpacing.xxs,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.pillAll,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, letterSpacing: 0.2),
      ),
    );
  }
}
