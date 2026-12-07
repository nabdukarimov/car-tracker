import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Statistika: kategoriyalar va oylar bo'yicha diagrammalar (7-bosqich).
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistika')),
      body: const EmptyState(
        icon: Icons.pie_chart_rounded,
        title: 'Statistika uchun ma\'lumot yo\'q',
        message:
            'Xarajat qo\'shilgach, ular kategoriya va oylar bo\'yicha shu yerda tahlil qilinadi.',
      ),
    );
  }
}
