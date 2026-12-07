import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/car_card.dart';
import '../../widgets/empty_state.dart';
import '../cars/car_form_screen.dart';

/// Asosiy oyna: tanlangan mashina, uning holati va xarajat qo'shish.
/// Holat va xarajat qo'shish 4- va 6-bosqichlarda qo'shiladi; hozircha
/// tanlangan mashina kartasi.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenCars});

  /// Mashinani almashtirish uchun Mashinalar bo'limiga o'tish.
  final VoidCallback onOpenCars;

  @override
  Widget build(BuildContext context) {
    final car = context.watch<AppState>().selectedCar;

    return Scaffold(
      appBar: AppBar(title: const Text('Car Tracker')),
      body: car == null
          ? EmptyState(
              icon: Icons.directions_car_filled_rounded,
              title: 'Hali mashina yo\'q',
              message:
                  'Xarajat va holatni kuzatish uchun birinchi mashinangizni qo\'shing.',
              actionLabel: 'Mashina qo\'shish',
              onAction: () => CarFormScreen.open(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                Gap.lg,
                Gap.sm,
                Gap.lg,
                Gap.lg,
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
              ],
            ),
    );
  }
}
