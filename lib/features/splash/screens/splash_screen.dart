import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/app_providers.dart';
import '../../../core/services/firebase_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _navigate();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    try {
      final onboarded = ref.read(onboardingCompleteProvider);
      if (!onboarded) {
        if (mounted) context.go('/onboarding');
        return;
      }

      final user = FirebaseService.instance.currentUser;
      if (user != null) {
        if (mounted) context.go('/dashboard');
      } else {
        if (mounted) context.go('/auth/login');
      }
    } catch (e) {
      // If anything goes wrong, go to login
      if (mounted) context.go('/auth/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated gradient background
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) {
              return CustomPaint(
                painter: _ParticlePainter(
                  progress: _particleController.value,
                  color: AppColors.primary,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [
                  AppColors.primary.withValues(alpha: 0.08),
                  AppColors.background.withValues(alpha: 0.95),
                  AppColors.background,
                ],
              ),
            ),
          ),

          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo with pulsing glow
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final glowOpacity =
                        0.3 + (_pulseController.value * 0.4);
                    final scale = 1.0 + (_pulseController.value * 0.05);
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primary,
                              AppColors.accent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary
                                  .withValues(alpha: glowOpacity),
                              blurRadius: 40 + (_pulseController.value * 20),
                              spreadRadius: 5,
                            ),
                            BoxShadow(
                              color: AppColors.accent
                                  .withValues(alpha: glowOpacity * 0.5),
                              blurRadius: 60,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.psychology_rounded,
                          size: 52,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.5, 0.5),
                      end: const Offset(1, 1),
                      duration: 800.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 500.ms),
                const SizedBox(height: 32),

                // App name with gradient text
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                  ).createShader(bounds),
                  child: const Text(
                    'StudySpace AI',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 600.ms)
                    .slideY(begin: 0.3, duration: 600.ms),
                const SizedBox(height: 12),

                // Subtitle with shimmer effect
                const Text(
                  'Focus  •  Track  •  Achieve',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 600.ms)
                    .then()
                    .shimmer(
                      duration: 2000.ms,
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                const SizedBox(height: 60),

                // Loading indicator
                SizedBox(
                  width: 180,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      backgroundColor: AppColors.surfaceLight,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      minHeight: 3,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 900.ms, duration: 400.ms)
                    .then()
                    .shimmer(
                      duration: 1500.ms,
                      color: AppColors.accent.withValues(alpha: 0.5),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  final Color color;

  _ParticlePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    final random = Random(42);

    final colors = [
      AppColors.primary,
      AppColors.accent,
      AppColors.xpGold,
    ];

    final positions = <Offset>[];

    for (int i = 0; i < 40; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.2 + random.nextDouble() * 0.6;
      final basePSize = 1.5 + random.nextDouble() * 2.5;
      final pulseFactor = 1.0 + sin(progress * 2 * pi * 3 + i * 0.7) * 0.3;
      final particleSize = basePSize * pulseFactor;

      final y = (baseY - (progress * speed * size.height * 0.3)) % size.height;
      final x = baseX + sin(progress * 2 * pi + i) * 20;

      final opacity = (0.08 + random.nextDouble() * 0.25) *
          (1 - (y / size.height) * 0.5);

      final pColor = colors[i % colors.length];
      paint.color = pColor.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), particleSize, paint);
      positions.add(Offset(x, y));
    }

    // Draw connecting lines between nearby particles
    for (int i = 0; i < positions.length; i++) {
      for (int j = i + 1; j < positions.length; j++) {
        final dist = (positions[i] - positions[j]).distance;
        if (dist < 100) {
          final lineOpacity = (1 - dist / 100) * 0.08;
          linePaint.color = color.withValues(alpha: lineOpacity.clamp(0.0, 1.0));
          canvas.drawLine(positions[i], positions[j], linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
