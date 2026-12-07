import 'package:flutter/material.dart';

import '../widgets/animated_tab_stack.dart';
import '../widgets/floating_nav_bar.dart';
import 'cars/cars_screen.dart';
import 'expenses/expenses_screen.dart';
import 'home/home_screen.dart';
import 'stats/stats_screen.dart';

/// Ilovaning asosiy karkasi: 4 bo'lim va suzuvchi pastki menyu.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const homeTab = 0;
  static const carsTab = 3;

  static const _items = [
    FloatingNavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Asosiy',
    ),
    FloatingNavItem(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
      label: 'Xarajatlar',
    ),
    FloatingNavItem(
      icon: Icons.pie_chart_outline_rounded,
      selectedIcon: Icons.pie_chart_rounded,
      label: 'Statistika',
    ),
    FloatingNavItem(
      icon: Icons.directions_car_outlined,
      selectedIcon: Icons.directions_car_rounded,
      label: 'Mashinalar',
    ),
  ];

  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Kontent menyu ostidan ham ko'rinadi — menyu «suzib» turadi.
      extendBody: true,
      body: AnimatedTabStack(
        index: _index,
        children: [
          HomeScreen(onOpenCars: () => _select(carsTab)),
          const ExpensesScreen(),
          StatsScreen(onAddExpense: () => _select(homeTab)),
          const CarsScreen(),
        ],
      ),
      bottomNavigationBar: FloatingNavBar(
        items: _items,
        selectedIndex: _index,
        onSelected: _select,
      ),
    );
  }
}
