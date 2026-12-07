import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Ro'yxatdan o'tgan mashinalar (3-bosqichda to'ldiriladi).
class CarsScreen extends StatelessWidget {
  const CarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mashinalar')),
      body: const EmptyState(
        icon: Icons.garage_rounded,
        title: 'Mashinalar ro\'yxati bo\'sh',
        message: 'Ro\'yxatdan o\'tkazilgan mashinalar shu yerda ko\'rinadi.',
      ),
    );
  }
}
