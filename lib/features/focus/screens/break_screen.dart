import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../providers/focus_provider.dart';

class BreakScreen extends ConsumerWidget {
  const BreakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(focusTimerProvider);

    // Guard: if no active session, redirect to dashboard
    if (timerState.session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/dashboard');
      });
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    ref.listen<FocusTimerState>(focusTimerProvider, (prev, next) {
      if (next.phase == FocusPhase.focus) {
        context.go('/focus/running');
      }
      if (next.phase == FocusPhase.completed) {
        context.go('/focus/complete');
      }
    });

    final isLongBreak = timerState.phase == FocusPhase.longBreak;
    final breakColor = isLongBreak ? AppColors.accent : AppColors.success;
    final breakGradient = isLongBreak
        ? [AppColors.accent, AppColors.primary]
        : [AppColors.success, const Color(0xFF00BFA5)];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Subtle animated rings
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(seconds: 8),
              builder: (context, value, child) {
                return CustomPaint(
                  painter: _BreakRingPainter(
                    progress: value,
                    color: breakColor,
                  ),
                  size: const Size(320, 320),
                );
              },
            ),
          ),

          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon with glow
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            breakColor.withValues(alpha: 0.15),
                            breakColor.withValues(alpha: 0.05),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: breakColor.withValues(alpha: 0.15),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: breakGradient,
                        ).createShader(bounds),
                        child: Icon(
                          isLongBreak
                              ? Icons.self_improvement_rounded
                              : Icons.coffee_rounded,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    ).animate().scale(
                        duration: 600.ms, curve: Curves.elasticOut),

                    const SizedBox(height: 32),

                    // Title
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: breakGradient,
                      ).createShader(bounds),
                      child: Text(
                        isLongBreak ? 'Long Break' : 'Short Break',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms),

                    const SizedBox(height: 8),

                    const Text(
                      'Take a moment to rest. You earned it!',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 300.ms),

                    const SizedBox(height: 40),

                    // Timer in glassmorphism card
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 24),
                      decoration: BoxDecoration(
                        color: AppColors.glassWhite,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.glassBorder),
                        boxShadow: [
                          BoxShadow(
                            color: breakColor.withValues(alpha: 0.1),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Text(
                        Helpers.formatTimerDuration(timerState.remaining),
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: 4,
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.9, 0.9)),

                    const SizedBox(height: 40),

                    // Skip button
                    GestureDetector(
                      onTap: () =>
                          ref.read(focusTimerProvider.notifier).skipPhase(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: breakGradient),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: breakColor.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Skip Break',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(Icons.arrow_forward_rounded,
                                color: Colors.white, size: 18),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _BreakRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (int i = 0; i < 3; i++) {
      final radius = (size.width / 2) * (0.5 + 0.2 * i);
      final alpha = (0.08 - 0.02 * i).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BreakRingPainter oldDelegate) => false;
}
