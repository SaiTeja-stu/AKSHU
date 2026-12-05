import 'package:flutter/material.dart';
import '../theme/akshu_theme.dart';

/// Clean MNC-minimal surface (replaces heavy Neumorphic/Claymorphic shadows).
class NeuContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool isPressed;
  final Color? color;
  final VoidCallback? onTap;

  const NeuContainer({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 14,
    this.isPressed = false,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color ?? AkshuColors.surfaceAlt,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AkshuColors.border, width: 1),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

class ClayCard extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final VoidCallback? onTap;

  const ClayCard({
    super.key,
    required this.child,
    this.accentColor = AkshuColors.primary,
    this.padding,
    this.borderRadius = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AkshuColors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: accentColor == AkshuColors.primary
              ? AkshuColors.border
              : accentColor.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: card,
      ),
    );
  }
}

class ClayButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final VoidCallback? onPressed;
  final bool isLoading;

  const ClayButton({
    super.key,
    required this.label,
    this.icon,
    this.color = AkshuColors.primary,
    this.textColor = Colors.white,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2, color: textColor),
                )
              else if (icon != null)
                Icon(icon, size: 17, color: textColor),
              if (icon != null || isLoading) const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
