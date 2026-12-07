import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/car.dart';
import '../../models/expense.dart';
import '../../models/expense_category.dart';
import '../../state/app_state.dart';
import '../../theme/app_tokens.dart';
import '../../utils/expense_list.dart';
import '../../utils/formatters.dart';
import '../../widgets/category_grid.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/plate_badge.dart';
import '../cars/car_form_screen.dart';
import 'expense_form_screen.dart';

/// Xarajatlar bo'limi: tanlangan mashina xarajatlari oylar bo'yicha,
/// yangidan eskiga. Davr va kategoriya filtri, filtrlangan jami.
/// Qatorni bosish — tahrirlash, chapga surish — o'chirish (tasdiq bilan).
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  ExpenseFilter _filter = const ExpenseFilter();

  /// Surib o'chirilgan, lekin bazadan hali qaytmagan yozuvlar —
  /// `Dismissible` daraxtdan darhol chiqishi kerak.
  final Set<int> _removing = {};

  void _setFilter(ExpenseFilter f) {
    HapticFeedback.selectionClick();
    setState(() => _filter = f);
  }

  void _toggleCategory(ExpenseCategory c) {
    final next = {..._filter.categories};
    if (!next.remove(c)) next.add(c);
    _setFilter(_filter.copyWith(categories: next));
  }

  Future<void> _addExpense(Car car) async {
    final category = await showModalBottomSheet<ExpenseCategory>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Qaysi xarajat?',
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
              const SizedBox(height: Gap.lg),
              CategoryGrid(onSelected: (c) => Navigator.pop(sheet, c)),
            ],
          ),
        ),
      ),
    );
    if (category != null && mounted) {
      await ExpenseFormScreen.open(context, car: car, category: category);
    }
  }

  Future<bool> _confirmDelete(Expense e) => confirmDestructive(
    context,
    title: 'Xarajatni o\'chirasizmi?',
    message:
        '${e.category.label}, ${formatSum(e.amount)}, ${formatDate(e.date)}. '
        'Bu amalni qaytarib bo\'lmaydi.',
  );

  Future<void> _delete(Expense e) async {
    setState(() => _removing.add(e.id!));
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AppState>().deleteExpense(e.id!);
      messenger.showSnackBar(
        SnackBar(content: Text('${e.category.label} xarajati o\'chirildi')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('O\'chirib bo\'lmadi')),
      );
    } finally {
      if (mounted) setState(() => _removing.remove(e.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final car = state.selectedCar;
    final scheme = Theme.of(context).colorScheme;

    if (car == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Xarajatlar')),
        body: EmptyState(
          icon: Icons.directions_car_filled_rounded,
          title: 'Hali mashina yo\'q',
          message:
              'Xarajatlar mashinaga bog\'lanadi — avval mashina qo\'shing.',
          actionLabel: 'Mashina qo\'shish',
          onAction: () => CarFormScreen.open(context),
        ),
      );
    }

    final all = state.expenses.where((e) => !_removing.contains(e.id)).toList();
    final filtered = _filter.apply(all, DateTime.now());
    final groups = groupByMonth(filtered);
    // Faqat shu mashinada uchraydigan kategoriyalar filtrda ko'rinadi.
    final used = {for (final e in all) e.category, ..._filter.categories};
    final bottom = Gap.lg + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Xarajatlar'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Gap.sm),
            child: PlateBadge(car.plateNumber, compact: true),
          ),
          IconButton.filled(
            key: const ValueKey('add-expense'),
            tooltip: 'Xarajat qo\'shish',
            style: IconButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
            ),
            onPressed: () => _addExpense(car),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: all.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_rounded,
              title: 'Xarajatlar yo\'q',
              message:
                  'Qo\'shilgan xarajatlar shu yerda oylar bo\'yicha ko\'rinadi.',
              actionLabel: 'Xarajat qo\'shish',
              onAction: () => _addExpense(car),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _Filters(
                    filter: _filter,
                    categories: [
                      for (final c in ExpenseCategory.values)
                        if (used.contains(c)) c,
                    ],
                    onPeriod: (p) => _setFilter(_filter.copyWith(period: p)),
                    onCategory: _toggleCategory,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
                  sliver: SliverToBoxAdapter(
                    child: _TotalCard(
                      total: totalOf(filtered),
                      count: filtered.length,
                      filtered: _filter.isActive,
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  // EmptyState ichida LayoutBuilder bor — o'lchamini oldindan
                  // hisoblab bo'lmaydi, shuning uchun qolgan joy to'liq beriladi.
                  SliverFillRemaining(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: bottom),
                      child: EmptyState(
                        icon: Icons.filter_alt_off_rounded,
                        title: 'Mos xarajat topilmadi',
                        message: 'Tanlangan davr va kategoriyada yozuv yo\'q.',
                        actionLabel: 'Filtrni tozalash',
                        actionIcon: Icons.clear_all_rounded,
                        onAction: () => _setFilter(const ExpenseFilter()),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, bottom),
                    sliver: SliverList.list(
                      children: [
                        for (final g in groups) ...[
                          _MonthHeader(group: g),
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (final e in g.expenses)
                                  _ExpenseTile(
                                    key: ValueKey('expense-${e.id}'),
                                    expense: e,
                                    car: car,
                                    confirmDelete: () => _confirmDelete(e),
                                    onDeleted: () => _delete(e),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.filter,
    required this.categories,
    required this.onPeriod,
    required this.onCategory,
  });

  final ExpenseFilter filter;
  final List<ExpenseCategory> categories;
  final ValueChanged<ExpensePeriod> onPeriod;
  final ValueChanged<ExpenseCategory> onCategory;

  @override
  Widget build(BuildContext context) {
    Widget row(List<Widget> chips) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
      child: Row(
        children: [
          for (final (i, c) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: Gap.sm),
            c,
          ],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: Gap.sm, bottom: Gap.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row([
            for (final p in ExpensePeriod.values)
              ChoiceChip(
                key: ValueKey('period-${p.name}'),
                label: Text(p.label),
                selected: filter.period == p,
                // Belgi chip'ni kengaytiradi — davrlar bir qatorga sig'sin.
                showCheckmark: false,
                onSelected: (_) => onPeriod(p),
              ),
          ]),
          // Bitta kategoriya bo'lsa, filtrlashning ma'nosi yo'q.
          if (categories.length > 1) ...[
            const SizedBox(height: Gap.sm),
            row([
              for (final c in categories)
                FilterChip(
                  key: ValueKey('filter-${c.name}'),
                  avatar: Icon(c.icon, color: c.color),
                  label: Text(c.label),
                  selected: filter.categories.contains(c),
                  // Belgi kategoriya ikonkasini yopib qo'yadi; tanlov fon
                  // rangi va chegarasi bilan ko'rinadi.
                  showCheckmark: false,
                  onSelected: (_) => onCategory(c),
                ),
            ]),
          ],
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.total,
    required this.count,
    required this.filtered,
  });

  final int total;
  final int count;
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              filtered ? 'Filtr bo\'yicha jami' : 'Jami',
              style: text.labelLarge?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: Gap.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatSum(total),
                key: const ValueKey('expenses-total'),
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            Text(
              '$count ta xarajat',
              style: text.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.group});

  final MonthGroup group;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xs, Gap.xl, Gap.xs, Gap.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(formatMonth(group.month), style: text.titleSmall),
          ),
          Text(
            formatSum(group.total),
            style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    super.key,
    required this.expense,
    required this.car,
    required this.confirmDelete,
    required this.onDeleted,
  });

  final Expense expense;
  final Car car;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = expense.category;
    final summary = expenseSummary(expense, car.fuelType);

    return Dismissible(
      key: ValueKey('dismiss-${expense.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(),
      onDismissed: (_) => onDeleted(),
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: Gap.xl),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'O\'chirish',
              style: text.labelLarge?.copyWith(color: scheme.onErrorContainer),
            ),
            const SizedBox(width: Gap.sm),
            Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
          ],
        ),
      ),
      child: InkWell(
        onTap: () => ExpenseFormScreen.open(
          context,
          car: car,
          category: c,
          expense: expense,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Gap.lg,
            vertical: Gap.md,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.color.withValues(alpha: 0.14),
                  borderRadius: Radii.controlAll,
                ),
                child: Icon(c.icon, color: c.color, size: 22),
              ),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.label, style: text.titleSmall),
                    if (summary.isNotEmpty)
                      Text(
                        summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatSum(expense.amount),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    formatDate(expense.date),
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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
