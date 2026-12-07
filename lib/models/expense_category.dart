import 'package:flutter/material.dart';

/// Xarajat kategoriyasi: nomi, ikonkasi va rangi.
///
/// Ikonka va rang ro'yxat, forma va diagrammada bir xil ishlatiladi.
/// `name` bazada saqlanadi — enum qiymatlari nomini o'zgartirmang.
enum ExpenseCategory {
  fuel('Yoqilg\'i', Icons.local_gas_station_rounded, Color(0xFF2563EB)),
  oil('Moy', Icons.oil_barrel_rounded, Color(0xFFD97706)),
  tires('Balon', Icons.tire_repair_rounded, Color(0xFF475569)),
  repair('Ta\'mir', Icons.build_rounded, Color(0xFFDC2626)),
  parts('Qism', Icons.settings_rounded, Color(0xFF7C3AED)),
  wash('Moyka', Icons.local_car_wash_rounded, Color(0xFF0891B2)),
  insurance('Sug\'urta', Icons.verified_user_rounded, Color(0xFF059669)),
  inspection('Texosmotr', Icons.fact_check_rounded, Color(0xFF65A30D)),
  fine('Jarima', Icons.gavel_rounded, Color(0xFFE11D48)),
  parking('Avtoturargoh', Icons.local_parking_rounded, Color(0xFF4F46E5)),
  tax('Soliq', Icons.account_balance_rounded, Color(0xFF9333EA)),
  battery(
    'Akkumulyator',
    Icons.battery_charging_full_rounded,
    Color(0xFFCA8A04),
  ),
  accessory('Aksessuar', Icons.shopping_bag_rounded, Color(0xFFDB2777)),
  other('Boshqa', Icons.more_horiz_rounded, Color(0xFF64748B));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static ExpenseCategory fromName(String name) =>
      values.firstWhere((e) => e.name == name, orElse: () => other);
}
