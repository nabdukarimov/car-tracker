import 'package:flutter/material.dart';

/// Mashina holati darajalari: moy, sug'urta, texosmotr va hokazo.
enum StatusLevel { good, warning, overdue, unknown }

/// Holat ranglari temaning bir qismi sifatida — yorug' va qorong'i
/// rejimda alohida qiymatlar bilan.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.good,
    required this.onGood,
    required this.warning,
    required this.onWarning,
    required this.overdue,
    required this.onOverdue,
  });

  final Color good;
  final Color onGood;
  final Color warning;
  final Color onWarning;
  final Color overdue;
  final Color onOverdue;

  static const light = StatusColors(
    good: Color(0xFFDCFCE7),
    onGood: Color(0xFF166534),
    warning: Color(0xFFFEF3C7),
    onWarning: Color(0xFF92400E),
    overdue: Color(0xFFFEE2E2),
    onOverdue: Color(0xFF991B1B),
  );

  static const dark = StatusColors(
    good: Color(0xFF14532D),
    onGood: Color(0xFFBBF7D0),
    warning: Color(0xFF78350F),
    onWarning: Color(0xFFFDE68A),
    overdue: Color(0xFF7F1D1D),
    onOverdue: Color(0xFFFECACA),
  );

  /// Berilgan daraja uchun (fon, matn) juftligi.
  (Color background, Color foreground) of(
    StatusLevel level,
    ColorScheme scheme,
  ) => switch (level) {
    StatusLevel.good => (good, onGood),
    StatusLevel.warning => (warning, onWarning),
    StatusLevel.overdue => (overdue, onOverdue),
    StatusLevel.unknown => (
      scheme.surfaceContainerHighest,
      scheme.onSurfaceVariant,
    ),
  };

  @override
  StatusColors copyWith({
    Color? good,
    Color? onGood,
    Color? warning,
    Color? onWarning,
    Color? overdue,
    Color? onOverdue,
  }) => StatusColors(
    good: good ?? this.good,
    onGood: onGood ?? this.onGood,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    overdue: overdue ?? this.overdue,
    onOverdue: onOverdue ?? this.onOverdue,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      good: Color.lerp(good, other.good, t)!,
      onGood: Color.lerp(onGood, other.onGood, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      overdue: Color.lerp(overdue, other.overdue, t)!,
      onOverdue: Color.lerp(onOverdue, other.onOverdue, t)!,
    );
  }
}
