import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/focus_provider.dart';

class SessionCompleteScreen extends ConsumerStatefulWidget {
  const SessionCompleteScreen({super.key});

  @override
  ConsumerState<SessionCompleteScreen> createState() => _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends ConsumerState<SessionCompleteScreen>
    with TickerProviderStateMixin {
  late AnimationController _confettiController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    HapticFeedback.heavyImpact();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowRateDialog();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _checkAndShowRateDialog() async {
    final prefs = await SharedPreferences.getInstance();
    int count = prefs.getInt('completed_sessions_count') ?? 0;
    count++;
    await prefs.setInt('completed_sessions_count', count);

    if (count % 3 == 0 && mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.star_rounded, color: AppColors.xpGold),
              SizedBox(width: 8),
              Text('Enjoying StudySpace?'),
            ],
          ),
          content: const Text(
            'If you find this app helpful for your focus, please consider rating us! It really helps.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later', style: TextStyle(color: AppColors.textTertiary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Thanks for your support!')),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Rate Now'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(focusTimerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Confetti particles
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                painter: _ConfettiPainter(
                  progress: _confettiController.value,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Glow pulse behind content
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Center(
                child: Container(
                  width: 250 + _pulseController.value * 50,
                  height: 250 + _pulseController.value * 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.success.withValues(alpha: 0.08 + _pulseController.value * 0.05),
                        AppColors.success.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Trophy icon with glow
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          AppColors.success.withValues(alpha: 0.15),
                          AppColors.success.withValues(alpha: 0.05),
                        ]),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: 0.25),
                            blurRadius: 50,
                            spreadRadius: 15,
                          ),
                        ],
                      ),
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [AppColors.xpGold, AppColors.success],
                        ).createShader(bounds),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          size: 68,
                          color: Colors.white,
                        ),
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0, 0),
                          end: const Offset(1, 1),
                          duration: 800.ms,
                          curve: Curves.elasticOut,
                        )
                        .then()
                        .shake(duration: 500.ms, hz: 2),
                    const SizedBox(height: 32),

                    // Title
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [AppColors.xpGold, AppColors.success],
                      ).createShader(bounds),
                      child: const Text(
                        'Session Complete! 🎉',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
                    const SizedBox(height: 10),
                    const Text(
                      "Amazing work! You're one step closer to your goals.",
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 36),

                    // Stats with animated counters
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _AnimatedStatBadge(
                          icon: Icons.timer_rounded,
                          label: 'Pomodoros',
                          targetValue: timerState.completedPomodoros,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 16),
                        _AnimatedStatBadge(
                          icon: Icons.bolt_rounded,
                          label: 'XP Earned',
                          targetValue: timerState.totalXpEarned,
                          prefix: '+',
                          color: AppColors.xpGold,
                        ),
                      ],
                    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
                    const SizedBox(height: 48),

                    // Dashboard button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.accent]),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            context.go('/dashboard');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.dashboard_rounded, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Back to Dashboard',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.05),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        context.go('/focus/setup');
                      },
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text('Start Another Session',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ).animate().fadeIn(delay: 700.ms),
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

// ─── Animated Stat Badge with counting animation ──────────────
class _AnimatedStatBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final int targetValue;
  final String prefix;
  final Color color;

  const _AnimatedStatBadge({
    required this.icon,
    required this.label,
    required this.targetValue,
    this.prefix = '',
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  color,
                  color.withValues(alpha: 0.7),
                ]),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: targetValue),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Text(
                  '$prefix$value',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Confetti Painter ─────────────────────────────────────────
class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    final colors = [
      AppColors.primary,
      AppColors.accent,
      AppColors.xpGold,
      AppColors.success,
      const Color(0xFFFF6B6B),
      const Color(0xFF00E5FF),
    ];

    for (int i = 0; i < 50; i++) {
      final startX = random.nextDouble() * size.width;
      final startY = -20.0 - random.nextDouble() * size.height * 0.3;
      final speed = 0.5 + random.nextDouble() * 0.8;
      final wobble = sin(progress * pi * 4 + i * 0.5) * 30;
      final rotation = progress * pi * 2 * (random.nextBool() ? 1 : -1);

      final y = startY + progress * speed * size.height * 1.6;
      final x = startX + wobble;
      final opacity = (1 - progress).clamp(0.0, 0.8);

      if (y < -30 || y > size.height + 30 || opacity <= 0) continue;

      paint.color = colors[i % colors.length].withValues(alpha: opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation + i * 0.3);

      // Mix of rectangles and circles
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 3 + random.nextDouble() * 3, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: 4 + random.nextDouble() * 6,
            height: 2 + random.nextDouble() * 3,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
