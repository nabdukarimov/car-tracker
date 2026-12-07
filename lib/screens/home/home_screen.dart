import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/car.dart';
import '../../models/db_date.dart';
import '../../state/app_state.dart';
import '../../theme/app_tokens.dart';
import '../../theme/status_colors.dart';
import '../../utils/calculations.dart';
import '../../utils/expense_list.dart';
import '../../utils/formatters.dart';
import '../../widgets/car_card.dart';
import '../../widgets/category_grid.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_tile.dart';
import '../cars/car_form_screen.dart';
import '../expenses/expense_form_screen.dart';

/// Asosiy oyna: tanlangan mashina, uning holati va xarajat qo'shish.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenCars});

  /// Mashinani almashtirish uchun Mashinalar bo'limiga o'tish.
  final VoidCallback onOpenCars;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final car = state.selectedCar;
    final text = Theme.of(context).textTheme;

    if (car == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Car Tracker')),
        body: EmptyState(
          icon: Icons.directions_car_filled_rounded,
          title: 'Hali mashina yo\'q',
          message:
              'Xarajat va holatni kuzatish uchun birinchi mashinangizni qo\'shing.',
          actionLabel: 'Mashina qo\'shish',
          onAction: () => CarFormScreen.open(context),
        ),
      );
    }

    final now = DateTime.now();
    final oilLeft = oilKmLeft(car);

    return Scaffold(
      appBar: AppBar(title: const Text('Car Tracker')),
      body: ListView(
        // Suzuvchi menyu ostida qolmasligi uchun uning balandligi
        // (MediaQuery orqali keladi) pastki bo'shliqqa qo'shiladi.
        padding: EdgeInsets.fromLTRB(
          Gap.lg,
          Gap.sm,
          Gap.lg,
          Gap.lg + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          CarCard(
            car: car,
            selected: true,
            onTap: onOpenCars,
            trailing: const Padding(
              padding: EdgeInsets.only(right: Gap.sm),
              child: Icon(Icons.swap_horiz_rounded),
            ),
          ),
          if (needsOilAlert(oilLeft)) ...[
            const SizedBox(height: Gap.md),
            _OilAlert(kmLeft: oilLeft!),
          ],
          const SizedBox(height: Gap.xl),
          Text('Holat', style: text.titleMedium),
          const SizedBox(height: Gap.md),
          _MonthTotalCard(total: monthTotal(state.expenses, now), now: now),
          const SizedBox(height: Gap.sm),
          _StatusGrid(tiles: _statusTiles(context, car, oilLeft, now)),
          const SizedBox(height: Gap.xl),
          Text('Xarajat qo\'shish', style: text.titleMedium),
          const SizedBox(height: Gap.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Gap.md),
              child: CategoryGrid(
                onSelected: (c) =>
                    ExpenseFormScreen.open(context, car: car, category: c),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _statusTiles(
    BuildContext context,
    Car car,
    int? oilLeft,
    DateTime now,
  ) {
    final today = dateOnly(now);
    // Kiritilmagan ko'rsatkich bosilsa — mashina formasi ochiladi.
    void editCar() => CarFormScreen.open(context, car: car);
    const fillHint = 'Kiritish uchun bosing';

    StatusTile document({
      required String key,
      required IconData icon,
      required String label,
      required DateTime? until,
    }) {
      final days = daysLeft(until, today);
      final level = documentLevel(days);
      return StatusTile(
        key: ValueKey(key),
        icon: icon,
        label: label,
        level: level,
        value: days == null ? statusLabel(level) : describeDaysLeft(days),
        caption: until == null ? fillHint : '${formatDate(until)} gacha',
        onTap: until == null ? editCar : null,
      );
    }

    final oilLevelNow = oilLevel(oilLeft);
    return [
      StatusTile(
        key: const ValueKey('status-mileage'),
        icon: Icons.speed_rounded,
        label: 'Probeg',
        value: formatKm(car.mileage),
        caption: 'hozirgi',
      ),
      if (car.fuelType.hasEngineOil)
        StatusTile(
          key: const ValueKey('status-oil'),
          icon: Icons.oil_barrel_rounded,
          label: 'Motor moyi',
          level: oilLevelNow,
          value: oilLeft == null
              ? statusLabel(oilLevelNow)
              : oilLeft >= 0
              ? formatKm(oilLeft)
              : '${formatKm(-oilLeft)} o\'tdi',
          caption: oilLeft == null
              ? fillHint
              : oilLeft >= 0
              ? 'almashtirishgacha qoldi'
              : 'har ${formatKm(car.oilChangeInterval)}da almashtiriladi',
          onTap: oilLeft == null ? editCar : null,
        ),
      document(
        key: 'status-insurance',
        icon: Icons.verified_user_rounded,
        label: 'Sug\'urta',
        until: car.insuranceUntil,
      ),
      document(
        key: 'status-inspection',
        icon: Icons.fact_check_rounded,
        label: 'Texosmotr',
        until: car.inspectionUntil,
      ),
      StatusTile(
        key: const ValueKey('status-tires'),
        icon: Icons.tire_repair_rounded,
        label: 'Balon qo\'yilganiga',
        // Balon uchun muddat qoidasi yo'q — faqat ma'lumot, rangsiz.
        level: car.tiresInstalledDate == null ? StatusLevel.unknown : null,
        value: car.tiresInstalledDate == null
            ? statusLabel(StatusLevel.unknown)
            : describeAge(car.tiresInstalledDate!, today),
        caption: car.tiresInstalledDate == null
            ? fillHint
            : '${formatDate(car.tiresInstalledDate!)} dan',
        onTap: car.tiresInstalledDate == null ? editCar : null,
      ),
    ];
  }
}

/// Ko'rsatkichlar ikki ustunda; har qatordagi kartalar bir xil balandlikda.
/// Toq sonli bo'lsa, oxirgisi butun qatorni egallaydi.
class _StatusGrid extends StatelessWidget {
  const _StatusGrid({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: Gap.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[i]),
                if (i + 1 < tiles.length) ...[
                  const SizedBox(width: Gap.sm),
                  Expanded(child: tiles[i + 1]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MonthTotalCard extends StatelessWidget {
  const _MonthTotalCard({required this.total, required this.now});

  final int total;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onPrimaryContainer.withValues(alpha: 0.8);
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shu oydagi xarajat',
                    style: text.labelLarge?.copyWith(color: muted),
                  ),
                  const SizedBox(height: Gap.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatSum(total),
                      key: const ValueKey('month-total'),
                      style: text.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  Text(
                    formatMonth(DateTime(now.year, now.month)),
                    style: text.bodyMedium?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            Icon(Icons.account_balance_wallet_rounded, size: 32, color: muted),
          ],
        ),
      ),
    );
  }
}

/// Moy almashtirishga 500 km dan kam qolganda chiqadigan ogohlantirish
/// (US-1.5).
class _OilAlert extends StatelessWidget {
  const _OilAlert({required this.kmLeft});

  final int kmLeft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg) = theme.extension<StatusColors>()!.of(
      StatusLevel.overdue,
      theme.colorScheme,
    );
    final overdue = kmLeft <= 0;
    return Semantics(
      liveRegion: true,
      child: Card(
        key: const ValueKey('oil-alert'),
        margin: EdgeInsets.zero,
        color: bg,
        child: Padding(
          padding: const EdgeInsets.all(Gap.lg),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: fg, size: 28),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      overdue
                          ? 'Moy almashtirish muddati o\'tdi'
                          : 'Moyni almashtirish vaqti yaqin',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      overdue
                          ? '${formatKm(-kmLeft)} ortiq yurildi. Moyni tezroq almashtiring.'
                          : 'Atigi ${formatKm(kmLeft)} qoldi.',
                      style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
