import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';

/// Pastki menyu bandi.
class FloatingNavItem {
  const FloatingNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Ekran pastida «suzib» turadigan, xira shishasimon fonli menyu.
///
/// Tanlangan band kengayib, ikonka yonida nomi chiqadi; qolganlari
/// faqat ikonka. Band almashganda kenglik, rang va ikonka animatsiya
/// bilan o'zgaradi.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: Gap.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: Radii.navAll,
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: Radii.navAll,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: NavMetrics.height,
                padding: const EdgeInsets.all(Gap.sm),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh.withValues(alpha: 0.82),
                  borderRadius: Radii.navAll,
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                // Tanlanmagan bandlar faqat ikonka (o'zgarmas kenglik),
                // tanlangani qolgan joyni oladi — uzun nom yoki katta shrift
                // bo'lsa nom «…» bilan qisqaradi, menyu sig'may qolmaydi.
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxSelected =
                        constraints.maxWidth -
                        (items.length - 1) * NavMetrics.iconSlot;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < items.length; i++)
                          _NavButton(
                            key: ValueKey('nav-$i'),
                            item: items[i],
                            selected: i == selectedIndex,
                            maxWidth: maxSelected,
                            onTap: () {
                              if (i == selectedIndex) return;
                              HapticFeedback.selectionClick();
                              onSelected(i);
                            },
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.item,
    required this.selected,
    required this.maxWidth,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final double maxWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : Motion.medium;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // Ekran kengligi o'zgarsa (aylantirish), animatsiya eski kenglikdan
        // boshlanadi — tashqi chegara menyudan toshib chiqishga yo'l qo'ymaydi.
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: AnimatedContainer(
            duration: duration,
            curve: Motion.emphasized,
            height: double.infinity,
            constraints: BoxConstraints(
              minWidth: NavMetrics.iconSlot,
              maxWidth: selected ? maxWidth : NavMetrics.iconSlot,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: selected ? Gap.lg + Gap.xs : Gap.lg,
            ),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : Colors.transparent,
              borderRadius: Radii.navAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tanlanganda ikonka kichik «sakrash» bilan almashadi.
                AnimatedSwitcher(
                  duration: duration,
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    selected ? item.selectedIcon : item.icon,
                    key: ValueKey(selected),
                    color: fg,
                    size: 24,
                  ),
                ),
                // Nom faqat tanlangan bandda: kenglik silliq ochiladi.
                Flexible(
                  child: AnimatedSize(
                    duration: duration,
                    curve: Motion.emphasized,
                    child: selected
                        ? Padding(
                            padding: const EdgeInsets.only(left: Gap.sm),
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: fg,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
