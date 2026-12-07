import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Asosiy oyna: tanlangan mashina, uning holati va xarajat qo'shish.
/// Hozircha faqat mashina yo'q holati (6-bosqichda to'ldiriladi).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onAddCar});

  final VoidCallback onAddCar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Car Tracker')),
      body: EmptyState(
        icon: Icons.directions_car_filled_rounded,
        title: 'Hali mashina yo\'q',
        message:
            'Xarajat va holatni kuzatish uchun birinchi mashinangizni qo\'shing.',
        actionLabel: 'Mashina qo\'shish',
        onAction: onAddCar,
      ),
    );
  }
}
