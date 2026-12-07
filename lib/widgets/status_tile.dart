import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../theme/status_colors.dart';

/// Holat darajasining matni — rang yonida doim yoziladi
/// (faqat rangga tayanilmaydi).
String statusLabel(StatusLevel level) => switch (level) {
  StatusLevel.good => 'Yaxshi',
  StatusLevel.warning => 'Yaqinlashmoqda',
  StatusLevel.overdue => 'Muddati o\'tgan',
  StatusLevel.unknown => 'Kiritilmagan',
};

/// Asosiy oynadagi bitta holat ko'rsatkichi: ikonka, nom, katta qiymat,
/// izoh va daraja belgisi.
class StatusTile extends StatelessWidget {
  const StatusTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.level,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;

  /// `null` — daraja ko'rsatilmaydi (masalan probeg).
  final StatusLevel? level;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final (bg, fg) = level == null
        ? (scheme.primaryContainer, scheme.onPrimaryContainer)
        : theme.extension<StatusColors>()!.of(level!, scheme);
    final unknown = level == StatusLevel.unknown;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Gap.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: Radii.controlAll,
                    ),
                    child: Icon(icon, size: 20, color: fg),
                  ),
                  const SizedBox(width: Gap.sm),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.md),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: (unknown ? text.titleMedium : text.titleLarge)
                      ?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: unknown ? scheme.onSurfaceVariant : null,
                      ),
                ),
              ),
              if (caption != null)
                Text(
                  caption!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (level != null && !unknown) ...[
                const Spacer(),
                const SizedBox(height: Gap.sm),
                _LevelBadge(label: statusLabel(level!), bg: bg, fg: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.sm, vertical: Gap.xs),
      decoration: BoxDecoration(color: bg, borderRadius: Radii.navAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: Gap.sm),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
