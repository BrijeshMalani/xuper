import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Professional animated gradient background widget
class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;

  const AnimatedBackground({super.key, required this.child, this.colors});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  final List<Color> _defaultColors = const [
    Color(0xFF0A0E27), // Deep dark blue
    Color(0xFF1A1F3A), // Dark blue-gray
    Color(0xFF2196F3), // Blue
    Color(0xFF1976D2), // Darker Blue
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ?? _defaultColors;
    // Ensure we have at least 4 colors
    final safeColors = colors.length >= 4
        ? colors
        : [
            ...colors,
            ...List.generate(
              4 - colors.length,
              (i) => _defaultColors[i % _defaultColors.length],
            ),
          ];

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(safeColors[0], safeColors[1], _animation.value)!,
                Color.lerp(safeColors[1], safeColors[2], _animation.value)!,
                Color.lerp(safeColors[2], safeColors[3], _animation.value)!,
                Color.lerp(safeColors[3], safeColors[0], _animation.value)!,
              ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Animated particles/orbs
              ...List.generate(5, (index) {
                return Positioned(
                  left:
                      (math.sin(_animation.value * 2 * math.pi + index) * 0.5 +
                          0.5) *
                      MediaQuery.of(context).size.width,
                  top:
                      (math.cos(_animation.value * 2 * math.pi + index * 0.5) *
                              0.5 +
                          0.5) *
                      MediaQuery.of(context).size.height,
                  child: Container(
                    width: 150 + (index * 30),
                    height: 150 + (index * 30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(
                            0xFF2196F3,
                          ).withOpacity(0.1 + (index * 0.05)),
                          const Color(0xFF2196F3).withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              // Shimmer effect
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(
                        (math.sin(_animation.value * math.pi * 2) * 0.8).clamp(
                          -1.0,
                          1.0,
                        ),
                        (math.cos(_animation.value * math.pi * 2) * 0.8).clamp(
                          -1.0,
                          1.0,
                        ),
                      ),
                      end: Alignment(
                        (-math.sin(_animation.value * math.pi * 2) * 0.8).clamp(
                          -1.0,
                          1.0,
                        ),
                        (-math.cos(_animation.value * math.pi * 2) * 0.8).clamp(
                          -1.0,
                          1.0,
                        ),
                      ),
                      colors: [
                        Colors.transparent,
                        Colors.white.withOpacity(0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              widget.child,
            ],
          ),
        );
      },
    );
  }
}

/// Glassmorphism container widget
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final Color? color;
  final BorderRadius? borderRadius;
  final EdgeInsets? padding;
  final EdgeInsets? margin;

  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 10.0,
    this.color,
    this.borderRadius,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        color: (color ?? Colors.white).withOpacity(0.1),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: blur,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Professional gradient button
class AnimatedGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final List<Color>? colors;
  final IconData? icon;
  final double? width;

  const AnimatedGradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.colors,
    this.icon,
    this.width,
  });

  final List<Color> _defaultColors = const [
    Color(0xFF2196F3), // Blue
    Color(0xFF1976D2), // Darker Blue
  ];

  @override
  Widget build(BuildContext context) {
    final colors = this.colors ?? _defaultColors;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF2196F3), // Blue
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
