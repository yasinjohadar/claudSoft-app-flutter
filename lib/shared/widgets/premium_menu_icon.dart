import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// A premium, stylized menu icon for the drawer.
class PremiumMenuIcon extends StatelessWidget {
  final Color? color;
  final double size;

  const PremiumMenuIcon({
    super.key,
    this.color,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    final iconColor = color ?? glass.textPrimary;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        shape: BoxShape.circle,
        border: Border.all(
          color: glass.borderColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 18,
              height: 2.2,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.3),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 12,
              height: 2.2,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.3),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 16,
              height: 2.2,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.3),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
