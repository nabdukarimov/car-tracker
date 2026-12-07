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
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Motion.medium,
      curve: Motion.emphasized,
      decoration: BoxDecoration(
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainer,
        // Tanlangan karta chiziq bilan emas, fon rangi, to'q ikonka va
        // belgi bilan ajraladi (dizayn qoidasi).
        borderRadius: Radii.cardAll,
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
                      // Wrap: tor ekran yoki katta shriftda sig'magan qism
                      // keyingi qatorga o'tadi (Row bo'lsa toshib chiqardi).
                      Wrap(
                        spacing: Gap.sm,
                        runSpacing: Gap.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Raqam lavhasi bo'linmaydi — kerak bo'lsa kichrayadi.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: PlateBadge(car.plateNumber, compact: true),
                          ),
                          Text('${car.year}', style: muted),
                        ],
                      ),
                      const SizedBox(height: Gap.sm),
                      Wrap(
                        spacing: Gap.md,
                        runSpacing: Gap.xs,
                        children: [
                          _Meta(
                            icon: fuelIcon(car.fuelType),
                            label: car.fuelType.label,
                          ),
                          _Meta(
                            icon: Icons.speed_rounded,
                            label: formatKm(car.mileage),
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

/// Ikonka + qisqa matn (yoqilg'i turi, probeg).
class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: Gap.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
