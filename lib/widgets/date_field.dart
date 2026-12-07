import 'package:flutter/material.dart';

import '../utils/formatters.dart';

import '../theme/app_tokens.dart';

/// Sana tanlash maydoni: bosilganda kalendar ochiladi, tanlangan sana
/// o'chirish tugmasi bilan tozalanishi mumkin (ixtiyoriy maydonlar uchun).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.icon = Icons.event_rounded,
    this.helper,
    this.errorText,
    this.clearable = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final IconData icon;
  final String? helper;

  /// Majburiy sana tanlanmagan bo'lsa ko'rsatiladigan xato.
  final String? errorText;

  /// `false` bo'lsa tozalash tugmasi yo'q (majburiy sanalar uchun).
  final bool clearable;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final initial = value ?? (now.isAfter(lastDate) ? lastDate : now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: label,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final v = value;
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: Radii.controlAll,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          errorText: errorText,
          prefixIcon: Icon(icon),
          suffixIcon: v == null || !clearable
              ? null
              : IconButton(
                  tooltip: 'Tozalash',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => onChanged(null),
                ),
        ),
        isEmpty: v == null,
        child: v == null ? null : Text(formatDate(v)),
      ),
    );
  }
}
