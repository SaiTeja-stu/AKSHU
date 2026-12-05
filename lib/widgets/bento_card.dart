import 'package:flutter/material.dart';
import '../theme/akshu_theme.dart';

/// Clean MNC-minimal card (replaces legacy glowing BentoCard across existing screens).
class BentoCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? glowColor;
  final Gradient? gradient;

  const BentoCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.glowColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AkshuColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AkshuColors.border, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
