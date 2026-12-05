import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/akshu_theme.dart';

/// Smooth slide + fade page transition for enterprise navigation.
class MncPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  MncPageRoute({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 260),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          pageBuilder: (_, _, _) => page,
          transitionsBuilder: (_, animation, _, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// Clean MNC-grade 3D tactile card with subtle press perspective & smooth theme animation.
class MncCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool enable3d;

  const MncCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 16,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
    this.enable3d = true,
  });

  @override
  State<MncCard> createState() => _MncCardState();
}

class _MncCardState extends State<MncCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AkshuColors.isDark;
    final bg = widget.backgroundColor ?? AkshuColors.surface;
    final border = widget.borderColor ?? AkshuColors.border;

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      transform: widget.enable3d && _pressed
          ? (Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..scaleByDouble(0.985, 0.985, 0.985, 1.0))
          : Matrix4.identity(),
      transformAlignment: Alignment.center,
      padding: widget.padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: border, width: 1),
        boxShadow: widget.enable3d
            ? [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: _pressed ? 0.15 : 0.35)
                      : Colors.black.withValues(alpha: _pressed ? 0.03 : 0.07),
                  blurRadius: _pressed ? 6 : 16,
                  offset: Offset(0, _pressed ? 2 : 8),
                ),
                if (isDark)
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.03),
                    blurRadius: 1,
                    offset: const Offset(0, -1),
                  ),
              ]
            : null,
      ),
      child: widget.child,
    );

    if (widget.onTap == null) return card;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: card,
    );
  }
}

/// Interactive 3D-shaded sphere/orb with orbital ring & specular depth.
class Mnc3dOrb extends StatefulWidget {
  final double size;
  final bool active;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const Mnc3dOrb({
    super.key,
    this.size = 76,
    this.active = true,
    this.color = AkshuColors.primary,
    this.icon = Icons.graphic_eq_rounded,
    this.onTap,
  });

  @override
  State<Mnc3dOrb> createState() => _Mnc3dOrbState();
}

class _Mnc3dOrbState extends State<Mnc3dOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final floatOffset = math.sin(_ctrl.value * 2 * math.pi) * 3.0;
          return Transform.translate(
            offset: Offset(0, widget.active ? floatOffset : 0),
            child: SizedBox(
              width: widget.size + 16,
              height: widget.size + 16,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: _ctrl.value * 2 * math.pi,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.002)
                        ..rotateX(0.95),
                      child: Container(
                        width: widget.size + 12,
                        height: widget.size + 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: widget.color.withValues(alpha: widget.active ? 0.45 : 0.15),
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.35, -0.35),
                        radius: 0.9,
                        colors: [
                          Color.lerp(widget.color, Colors.white, 0.45)!,
                          widget.color,
                          Color.lerp(widget.color, Colors.black, 0.55)!,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withValues(alpha: widget.active ? 0.38 : 0.12),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.icon,
                      color: Colors.white,
                      size: widget.size * 0.38,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Animated skeleton loading card for clean MNC loading states.
class MncSkeletonCard extends StatefulWidget {
  final double height;
  const MncSkeletonCard({super.key, this.height = 110});

  @override
  State<MncSkeletonCard> createState() => _MncSkeletonCardState();
}

class _MncSkeletonCardState extends State<MncSkeletonCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        final col = Color.lerp(
          AkshuColors.surface,
          AkshuColors.surfaceAlt,
          _ctrl.value,
        )!;
        return Container(
          height: widget.height,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: col,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AkshuColors.border),
          ),
        );
      },
    );
  }
}

/// Smooth entrance fade + slide-up animation for MNC-grade motion.
class MncFadeSlide extends StatelessWidget {
  final Widget child;
  final int delayMs;

  const MncFadeSlide({super.key, required this.child, this.delayMs = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: child,
          ),
        );
      },
    );
  }
}

/// Clean section label for grouped lists.
class MncSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const MncSectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AkshuColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Minimal Apple/Linear-style list row inside a grouped card.
class MncListRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const MncListRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AkshuColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AkshuColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  color: AkshuColors.textMuted,
                  size: 20,
                ),
          ],
        ),
      ),
    );
  }
}

/// Crisp MNC 3D-pressable action button.
class MncButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  final Color? textColor;
  final bool outlined;
  final bool isLoading;
  final VoidCallback? onPressed;

  const MncButton({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.textColor,
    this.outlined = false,
    this.isLoading = false,
    this.onPressed,
  });

  @override
  State<MncButton> createState() => _MncButtonState();
}

class _MncButtonState extends State<MncButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.outlined ? Colors.transparent : (widget.color ?? AkshuColors.primary);
    final fg = widget.outlined ? AkshuColors.textPrimary : (widget.textColor ?? Colors.white);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        transform: _pressed
            ? (Matrix4.identity()..scaleByDouble(0.97, 0.97, 0.97, 1.0))
            : Matrix4.identity(),
        transformAlignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: widget.outlined ? Border.all(color: AkshuColors.border, width: 1) : null,
          boxShadow: widget.outlined
              ? null
              : [
                  BoxShadow(
                    color: bg.withValues(alpha: _pressed ? 0.15 : 0.30),
                    blurRadius: _pressed ? 4 : 12,
                    offset: Offset(0, _pressed ? 2 : 5),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.isLoading)
              SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            else if (widget.icon != null)
              Icon(widget.icon, size: 17, color: fg),
            if (widget.icon != null || widget.isLoading) const SizedBox(width: 8),
            Flexible(
              child: Text(
                widget.label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
