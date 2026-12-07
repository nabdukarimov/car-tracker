import 'package:flutter/services.dart';

import 'formatters.dart';

/// Butun son kiritilayotganda minglarni avtomatik ajratadi:
/// «85000» yozilsa maydonda «85 000» ko'rinadi.
class GroupedIntFormatter extends TextInputFormatter {
  const GroupedIntFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > maxDigits) return oldValue;
    // Boshidagi nollarni olib tashlash («007» → «7»), lekin «0» qoladi.
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final text = digits.isEmpty ? '' : formatNumber(int.parse(digits));

    // Kursor oxiridan necha raqam uzoqda bo'lsa, o'shancha joyda qoladi.
    final digitsAfterCursor = newValue.text
        .substring(newValue.selection.end.clamp(0, newValue.text.length))
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    var offset = text.length;
    var seen = 0;
    while (offset > 0 && seen < digitsAfterCursor) {
      offset--;
      if (RegExp(r'[0-9]').hasMatch(text[offset])) seen++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// Kiritilgan harflarni katta harfga aylantiradi (davlat raqami, VIN).
class UpperCaseFormatter extends TextInputFormatter {
  const UpperCaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
