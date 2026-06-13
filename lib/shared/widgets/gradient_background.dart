import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final bool showParticles;
  final bool showOrbs;

  const GradientBackground({
    super.key,
    required this.child,
    this.showParticles = false,
    this.showOrbs = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppColors.backgroundDark,
                  AppColors.backgroundDark2,
                  AppColors.backgroundDark3,
                ]
              : [
                  AppColors.backgroundLight,
                  AppColors.backgroundLight2,
                  const Color(0xFFDCE8FF),
                ],
        ),
      ),
      child: Stack(
        children: [
          if (showOrbs) ...[
            _buildOrb(
              size: 300,
              top: -80,
              right: -80,
              color: AppColors.primary.withOpacity(isDark ? 0.15 : 0.1),
            ),
            _buildOrb(
              size: 250,
              bottom: 100,
              left: -60,
              color: AppColors.secondary.withOpacity(isDark ? 0.12 : 0.08),
            ),
            _buildOrb(
              size: 180,
              top: 200,
              left: 50,
              color: AppColors.accent.withOpacity(isDark ? 0.08 : 0.05),
            ),
          ],
          child,
        ],
      ),
    );
  }

  Widget _buildOrb({
    required double size,
    double? top,
    double? bottom,
    double? left,
    double? right,
    required Color color,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;

  const AnimatedGradientBackground({super.key, required this.child});

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState
    extends State<AnimatedGradientBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late Animation<double> _animation1;
  late Animation<double> _animation2;

  @override
  void initState() {
    super.initState();
    _controller1 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _controller2 = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _animation1 = Tween<double>(begin: 0, end: 2 * pi).animate(_controller1);
    _animation2 = Tween<double>(begin: 0, end: 2 * pi).animate(_controller2);
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_animation1, _animation2]),
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(
                cos(_animation1.value) * 0.5,
                sin(_animation1.value) * 0.5,
              ),
              end: Alignment(
                cos(_animation2.value) * 0.5,
                sin(_animation2.value) * 0.5,
              ),
              colors: const [
                AppColors.backgroundDark,
                AppColors.backgroundDark2,
                AppColors.backgroundDark3,
                Color(0xFF0D1642),
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}
