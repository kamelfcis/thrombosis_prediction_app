import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/extensions/context_extensions.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _glowController;
  late Animation<double> _pulseAnim;
  late Animation<double> _rotateAnim;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _rotateAnim = Tween<double>(begin: 0, end: 2 * pi).animate(
      CurvedAnimation(parent: _rotateController, curve: Curves.linear),
    );
    _glowAnim = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 3500));
    if (!mounted) return;

    // Always show onboarding on every launch
    context.go('/onboarding');
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // Animated background
          _AnimatedMeshBackground(rotateAnim: _rotateAnim),

          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                AnimatedBuilder(
                  animation: Listenable.merge([_pulseAnim, _glowAnim]),
                  builder: (context, _) {
                    return Transform.scale(
                      scale: _pulseAnim.value,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary
                                  .withOpacity(_glowAnim.value),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                            BoxShadow(
                              color: AppColors.secondary
                                  .withOpacity(_glowAnim.value * 0.6),
                              blurRadius: 60,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 60,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // App Name
                Text(
                  l10n.appNameSplash,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 8,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 8),

                Text(
                  l10n.appSubtitleSplash,
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 12),

                Container(
                  width: 60,
                  height: 2,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 900.ms, duration: 600.ms)
                    .scaleX(begin: 0, end: 1),

                const SizedBox(height: 12),

                Text(
                  l10n.aiPoweredHealthcare,
                  style: TextStyle(
                    color: AppColors.textSecondaryDark.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 2,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1100.ms, duration: 600.ms),

                const SizedBox(height: 80),

                // Loading indicator
                SizedBox(
                  width: 200,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1500.ms, duration: 600.ms),

                const SizedBox(height: 16),

                Text(
                  l10n.loading,
                  style: TextStyle(
                    color: AppColors.textSecondaryDark.withOpacity(0.5),
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ).animate().fadeIn(delay: 1700.ms, duration: 600.ms),
              ],
            ),
          ),

          // Version
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Text(
              'v${AppConstants.appVersion}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondaryDark.withOpacity(0.3),
                fontSize: 11,
              ),
            ).animate().fadeIn(delay: 2000.ms),
          ),
        ],
      ),
    );
  }
}

class _AnimatedMeshBackground extends StatelessWidget {
  final Animation<double> rotateAnim;

  const _AnimatedMeshBackground({required this.rotateAnim});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: rotateAnim,
      builder: (context, _) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _MeshPainter(angle: rotateAnim.value),
        );
      },
    );
  }
}

class _MeshPainter extends CustomPainter {
  final double angle;

  _MeshPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;

    for (int i = 0; i < 8; i++) {
      final a = angle + (i * pi / 4);
      final x1 = cx + cos(a) * size.width * 0.8;
      final y1 = cy + sin(a) * size.height * 0.8;
      canvas.drawLine(Offset(cx, cy), Offset(x1, y1), paint);
    }

    final orbPaint = Paint()
      ..color = AppColors.secondary.withOpacity(0.03)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(
        cx + cos(angle * 0.5) * 150,
        cy + sin(angle * 0.3) * 200,
      ),
      180,
      orbPaint,
    );

    final orbPaint2 = Paint()
      ..color = AppColors.accent.withOpacity(0.03)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(
        cx + cos(angle * 0.3 + pi) * 200,
        cy + sin(angle * 0.5 + pi) * 150,
      ),
      140,
      orbPaint2,
    );
  }

  @override
  bool shouldRepaint(_MeshPainter old) => old.angle != angle;
}
