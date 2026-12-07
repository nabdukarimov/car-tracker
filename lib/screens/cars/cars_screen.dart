import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/car.dart';
import '../../state/app_state.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/car_card.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import 'car_form_screen.dart';

/// Ro'yxatdan o'tgan mashinalar: tanlash, qo'shish, tahrirlash, o'chirish.
class CarsScreen extends StatelessWidget {
  const CarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final cars = state.cars;
    final selectedId = state.selectedCar?.id;
    // Kontent suzuvchi menyu ostida qolmasligi uchun pastki bo'shliq
    // (menyu balandligi MediaQuery orqali keladi).
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mashinalar'),
        // Qo'shish tugmasi sarlavhada: pastda suzuvchi menyu bilan
        // to'qnashmaydi.
        actions: [
          if (cars.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: Gap.md),
              child: IconButton.filled(
                key: const ValueKey('add-car'),
                tooltip: 'Mashina qo\'shish',
                // AppBar o'z IconButtonTheme'i bilan ikonka rangini
                // xiralashtiradi — ranglar aniq beriladi.
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                onPressed: () => CarFormScreen.open(context),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
        ],
      ),
      body: cars.isEmpty
          ? EmptyState(
              icon: Icons.garage_rounded,
              title: 'Mashinalar ro\'yxati bo\'sh',
              message: 'Birinchi mashinangizni ro\'yxatdan o\'tkazing.',
              actionLabel: 'Mashina qo\'shish',
              onAction: () => CarFormScreen.open(context),
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(
                Gap.lg,
                Gap.sm,
                Gap.lg,
                bottom + Gap.lg,
              ),
              itemCount: cars.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
              itemBuilder: (context, i) {
                final car = cars[i];
                return CarCard(
                  key: ValueKey('car-${car.id}'),
                  car: car,
                  selected: car.id == selectedId,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    state.selectCar(car.id!);
                  },
                  trailing: _CarMenu(car: car),
                );
              },
            ),
    );
  }
}

enum _CarAction { edit, delete }

class _CarMenu extends StatelessWidget {
  const _CarMenu({required this.car});

  final Car car;

  Future<void> _delete(BuildContext context) async {
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final count = await state.expenseCountFor(car.id!);
    if (!context.mounted) return;

    final ok = await confirmDestructive(
      context,
      title: '${car.title} o\'chirilsinmi?',
      message: count == 0
          ? 'Mashina ro\'yxatdan o\'chiriladi.'
          : 'Mashina va uning $count ta xarajati butunlay o\'chiriladi. '
                'Buni qaytarib bo\'lmaydi.',
    );
    if (!ok) return;
    await state.deleteCar(car.id!);
    messenger.showSnackBar(SnackBar(content: Text('${car.title} o\'chirildi')));
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_CarAction>(
      key: ValueKey('car-menu-${car.id}'),
      tooltip: 'Amallar',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => switch (action) {
        _CarAction.edit => CarFormScreen.open(context, car: car),
        _CarAction.delete => _delete(context),
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _CarAction.edit,
          child: ListTile(
            leading: Icon(Icons.edit_rounded),
            title: Text('Tahrirlash'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: _CarAction.delete,
          child: ListTile(
            leading: Icon(
              Icons.delete_outline_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              'O\'chirish',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
