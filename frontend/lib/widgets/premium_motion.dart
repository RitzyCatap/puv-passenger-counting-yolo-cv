import 'package:material_ui/material_ui.dart';

class PremiumReveal extends StatelessWidget {
  final Widget child;

  const PremiumReveal({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (reduceMotion) {
      return child;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, content) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 6),
            child: content,
          ),
        );
      },
    );
  }
}

class PremiumSurface extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;

  const PremiumSurface({
    super.key,
    required this.child,
    required this.padding,
    required this.color,
    required this.borderColor,
    this.radius = 16,
  });

  @override
  State<PremiumSurface> createState() => _PremiumSurfaceState();
}

class _PremiumSurfaceState extends State<PremiumSurface> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return MouseRegion(
      onEnter: (_) {
        if (mounted) {
          setState(() => _hovered = true);
        }
      },
      onExit: (_) {
        if (mounted) {
          setState(() => _hovered = false);
        }
      },
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: double.infinity,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: widget.borderColor),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF123D36)
                  .withValues(alpha: _hovered ? 0.09 : 0.04),
              blurRadius: _hovered ? 20 : 12,
              offset: Offset(0, _hovered ? 6 : 3),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

class PremiumChartBar extends StatelessWidget {
  final double value;
  final Color color;
  final Color backgroundColor;

  const PremiumChartBar({
    super.key,
    required this.value,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            color: color,
            backgroundColor: backgroundColor,
          ),
        );
      },
    );
  }
}
