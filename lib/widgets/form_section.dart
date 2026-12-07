import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Formadagi bo'lim: ikonkali sarlavha va ichidagi maydonlar bitta
/// kartada, maydonlar orasida bir xil bo'shliq bilan.
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.subtitle,
    this.color,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Ikonka rangi (masalan xarajat kategoriyasi rangi); berilmasa —
  /// temaning asosiy rangi.
  final Color? color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color:
                        color?.withValues(alpha: 0.15) ??
                        scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(Radii.control - 4),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: color ?? scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            for (final child in children) ...[
              const SizedBox(height: Gap.md),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
