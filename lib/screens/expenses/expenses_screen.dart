import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Xarajatlar ro'yxati (5-bosqichda to'ldiriladi).
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xarajatlar')),
      body: const EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'Xarajatlar yo\'q',
        message: 'Qo\'shilgan xarajatlar shu yerda oylar bo\'yicha ko\'rinadi.',
      ),
    );
  }
}
