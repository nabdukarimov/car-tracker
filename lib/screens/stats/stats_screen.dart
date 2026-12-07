import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_tokens.dart';
import '../../utils/expense_list.dart';
import '../../utils/formatters.dart';
import '../../utils/statistics.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/plate_badge.dart';
import '../cars/car_form_screen.dart';

/// Statistika: tanlangan davrdagi jami, kategoriyalar bo'yicha taqsimot
/// (doiraviy diagramma va foizli ro'yxat) va oxirgi 6 oy diagrammasi.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.onAddExpense});

  /// Xarajat yo'q holatidagi tugma: Asosiy oynadagi kategoriyalar to'riga.
  final VoidCallback onAddExpense;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  ExpensePeriod _period = ExpensePeriod.thisMonth;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final car = state.selectedCar;
    const title = Text('Statistika');

    if (car == null || state.expenses.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: EmptyState(
          icon: Icons.pie_chart_rounded,
          title: 'Statistika uchun ma\'lumot yo\'q',
          message: car == null
              ? 'Avval mashina qo\'shing — statistika uning xarajatlari bo\'yicha tuziladi.'
              : 'Xarajat qo\'shilgach, ular kategoriya va oylar bo\'yicha shu yerda tahlil qilinadi.',
          actionLabel: car == null ? 'Mashina qo\'shish' : 'Xarajat qo\'shish',
          onAction: car == null
              ? () => CarFormScreen.open(context)
              : widget.onAddExpense,
        ),
      );
    }

    final now = DateTime.now();
    // Xarajatlar bo'limidagi filtr bilan bir xil — jami summalar mos keladi.
    final filtered = ExpenseFilter(period: _period).apply(state.expenses, now);
    final total = totalOf(filtered);
    final shares = categoryBreakdown(filtered);

    return Scaffold(
      appBar: AppBar(
        title: title,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Gap.lg),
            child: PlateBadge(car.plateNumber, compact: true),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          Gap.lg,
          Gap.sm,
          Gap.lg,
          Gap.lg + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final p in statsPeriods)
                ChoiceChip(
                  key: ValueKey('stats-period-${p.name}'),
                  label: Text(p.label),
                  selected: _period == p,
                  showCheckmark: false,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _period = p);
                  },
                ),
            ],
          ),
          const SizedBox(height: Gap.md),
          _TotalCard(total: total, count: filtered.length),
          const SizedBox(height: Gap.md),
          _SectionCard(
            title: 'Kategoriyalar bo\'yicha',
            child: shares.isEmpty
                ? const _NoData(text: 'Bu davrda xarajat yo\'q')
                : Column(
                    children: [
                      _CategoryPie(shares: shares),
                      const SizedBox(height: Gap.lg),
                      for (final s in shares) _ShareRow(share: s),
                    ],
                  ),
          ),
          const SizedBox(height: Gap.md),
          _SectionCard(
            title: 'Oxirgi 6 oy',
            child: _MonthsBarChart(months: lastMonths(state.expenses, now)),
          ),
        ],
      ),
    );
  }
}

Duration _chartDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : Motion.medium;

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.count});

  final int total;
  final int count;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jami', style: text.labelLarge?.copyWith(color: muted)),
            const SizedBox(height: Gap.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatSum(total),
                key: const ValueKey('stats-total'),
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            Text(
              '$count ta xarajat',
              key: const ValueKey('stats-count'),
              style: text.bodyMedium?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: Gap.lg),
            child,
          ],
        ),
      ),
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.xl),
      child: Column(
        children: [
          Icon(Icons.event_busy_rounded, color: scheme.onSurfaceVariant),
          const SizedBox(height: Gap.sm),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Halqa ko'rinishidagi doiraviy diagramma; o'rtasida kategoriyalar soni
/// (jami summa yuqoridagi kartada).
class _CategoryPie extends StatelessWidget {
  const _CategoryPie({required this.shares});

  final List<CategoryShare> shares;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 64,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(enabled: false),
              sections: [
                for (final s in shares)
                  PieChartSectionData(
                    value: s.total.toDouble(),
                    color: s.category.color,
                    radius: 28,
                    showTitle: false,
                  ),
              ],
            ),
            duration: _chartDuration(context),
          ),
          // Diagramma o'rtasidagi matn ekran o'quvchisi uchun ham.
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${shares.length} ta',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'kategoriya',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({required this.share});

  final CategoryShare share;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = share.category;
    return Padding(
      key: ValueKey('share-${c.name}'),
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.color.withValues(alpha: 0.14),
              borderRadius: Radii.controlAll,
            ),
            child: Icon(c.icon, color: c.color, size: 20),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        c.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    // Tor ekran va katta shriftda summa biroz kichrayadi.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          formatSum(share.total),
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.xs),
                ClipRRect(
                  borderRadius: Radii.navAll,
                  child: LinearProgressIndicator(
                    value: share.percent / 100,
                    minHeight: 6,
                    color: c.color,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: Gap.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${share.count} ta',
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      formatPercent(share.percent),
                      style: text.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Oxirgi 6 oy ustunli diagrammasi: joriy oy to'q rangda, qiymatlar
/// ustunlar tepasida qisqa ko'rinishda.
class _MonthsBarChart extends StatelessWidget {
  const _MonthsBarChart({required this.months});

  final List<MonthTotal> months;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final max = months.fold(0, (m, e) => e.total > m ? e.total : m);
    // Tepadagi yozuvga joy qolsin.
    final maxY = max == 0 ? 1.0 : max * 1.25;
    final last = months.length - 1;

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(
            enabled: false,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Colors.transparent,
              tooltipPadding: EdgeInsets.zero,
              tooltipMargin: Gap.xs,
              getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                formatCompactSum(months[group.x].total),
                text.labelSmall!.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      formatShortMonth(months[i].month),
                      style: text.labelMedium?.copyWith(
                        color: i == last
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                        fontWeight: i == last ? FontWeight.w700 : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (final (i, m) in months.indexed)
              BarChartGroupData(
                x: i,
                showingTooltipIndicators: m.total > 0 ? const [0] : const [],
                barRods: [
                  BarChartRodData(
                    toY: m.total.toDouble(),
                    width: 22,
                    color: i == last
                        ? scheme.primary
                        : scheme.primary.withValues(alpha: 0.35),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(Gap.sm),
                    ),
                  ),
                ],
              ),
          ],
        ),
        duration: _chartDuration(context),
      ),
    );
  }
}
