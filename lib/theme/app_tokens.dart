import 'package:flutter/material.dart';

/// Dizayn o'lchamlari: bo'shliqlar va radiuslar.
/// Vidjetlarda raqam qattiq yozilmaydi — shu yerdan olinadi.
abstract final class Gap {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class Radii {
  static const double card = 20;
  static const double control = 14;

  static const double nav = 999;

  static const BorderRadius navAll = BorderRadius.all(Radius.circular(nav));
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius controlAll = BorderRadius.all(
    Radius.circular(control),
  );
}

/// Animatsiya davomiyliklari va egri chiziqlari (Material 3 motion).
abstract final class Motion {
  static const Duration short = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 350);

  /// Kenglik, rang kabi o'zgarishlar uchun asosiy egri chiziq.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
}

/// Suzuvchi pastki menyu o'lchamlari.
abstract final class NavMetrics {
  static const double height = 68;

  /// Kontent menyu ostida qolib ketmasligi uchun pastki bo'shliq
  /// (menyu balandligi + uning ostidagi chekka + zaxira).
  static const double clearance = height + Gap.md + Gap.xl;
}

/// Ilovaning asosiy rangi — butun rang sxemasi shundan hosil bo'ladi.
const Color seedColor = Color(0xFF0F766E);
