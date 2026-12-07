import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Davlat raqami — haqiqiy raqam lavhasiga o'xshash ko'rinishda:
/// oq fon, qora hoshiya, qalin harflar. Rejimdan qat'i nazar oq qoladi.
class PlateBadge extends StatelessWidget {
  const PlateBadge(this.plate, {super.key, this.compact = false});

  final String plate;
  final bool compact;

  /// «01A123BC» → «01 A 123 BC» (O'zbekiston formati); boshqa
  /// ko'rinishdagi raqam o'zgarishsiz qoladi.
  static String pretty(String plate) {
    final p = plate.replaceAll(' ', '');
    final m =
        RegExp(r'^(\d{2})([A-Z])(\d{3})([A-Z]{2})$').firstMatch(p) ??
        RegExp(r'^(\d{2})(\d{3})([A-Z]{3})$').firstMatch(p);
    if (m == null) return plate;
    return [for (var i = 1; i <= m.groupCount; i++) m.group(i)].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: PlateColors.background,
        borderRadius: BorderRadius.circular(Radii.plate),
        border: Border.all(color: PlateColors.foreground, width: 1.5),
      ),
      child: Text(
        pretty(plate),
        style: TextStyle(
          color: PlateColors.foreground,
          fontWeight: FontWeight.w800,
          fontSize: compact ? 11 : 13,
          letterSpacing: 0.6,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
