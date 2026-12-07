import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/expense_category.dart';
import '../theme/app_tokens.dart';

/// Xarajat kategoriyalari to'ri: har biri o'z rangidagi ikonka va nom.
/// Bosilganda [onSelected] shu kategoriya bilan chaqiriladi.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key, required this.onSelected});

  final ValueChanged<ExpenseCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Tor ekranda 3 ustun, odatdagi telefonda 4.
        final columns = constraints.maxWidth < 300 ? 3 : 4;
        final tileWidth =
            (constraints.maxWidth - (columns - 1) * Gap.sm) / columns;
        return Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.md,
          children: [
            for (final c in ExpenseCategory.values)
              SizedBox(
                width: tileWidth,
                child: _CategoryTile(
                  category: c,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelected(c);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final ExpenseCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${category.label} xarajatini qo\'shish',
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('category-${category.name}'),
        onTap: onTap,
        borderRadius: Radii.controlAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.xs),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.14),
                  borderRadius: Radii.controlAll,
                ),
                child: Icon(category.icon, color: category.color, size: 26),
              ),
              const SizedBox(height: Gap.sm),
              // «Avtoturargoh», «Akkumulyator» kabi uzun so'zlar bo'linmaydi
              // — sig'masa shrift biroz kichrayadi.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  category.label,
                  style: text.labelMedium,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
