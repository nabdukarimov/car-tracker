import 'package:flutter/material.dart';

import '../models/car.dart';
import '../models/fuel_type.dart';
import '../theme/app_tokens.dart';
import '../utils/formatters.dart';
import 'plate_badge.dart';

/// Mashina kartasi: nomi, raqami, yili, yoqilg'isi va probegi.
/// Tanlangan mashina asosiy rangdagi hoshiya va belgi bilan ajralib turadi.
class CarCard extends StatelessWidget {
  const CarCard({
    super.key,
    required this.car,
    this.selected = false,
    this.onTap,
    this.trailing,
  });

  final Car car;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;

  static IconData fuelIcon(FuelType f) => switch (f) {
    FuelType.electric => Icons.bolt_rounded,
    FuelType.hybrid => Icons.eco_rounded,
    FuelType.methane || FuelType.propane => Icons.propane_tank_rounded,
    _ => Icons.local_gas_station_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return AnimatedContainer(
      duration: Motion.medium,
      curve: Motion.emphasized,
      decoration: BoxDecoration(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainer,
        borderRadius: Radii.cardAll,
        border: Border.all(
          color: selected ? scheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: Radii.cardAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.sm, Gap.lg),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(Radii.control),
                  ),
                  child: Icon(
                    Icons.directions_car_filled_rounded,
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    size: 28,
                  ),
                ),
                const SizedBox(width: Gap.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              car.title,
                              style: text.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (selected) ...[
                            const SizedBox(width: Gap.xs),
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: scheme.primary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: Gap.xs),
                      Row(
                        children: [
                          PlateBadge(car.plateNumber, compact: true),
                          const SizedBox(width: Gap.sm),
                          Text('${car.year}', style: muted),
                        ],
                      ),
                      const SizedBox(height: Gap.sm),
                      Row(
                        children: [
                          Icon(
                            fuelIcon(car.fuelType),
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: Gap.xs),
                          Text(car.fuelType.label, style: muted),
                          const SizedBox(width: Gap.md),
                          Icon(
                            Icons.speed_rounded,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: Gap.xs),
                          Flexible(
                            child: Text(
                              formatKm(car.mileage),
                              style: muted,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
