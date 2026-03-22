import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/services/firebase_service.dart';
import '../providers/focus_provider.dart';

class FocusRunningScreen extends ConsumerStatefulWidget {
  const FocusRunningScreen({super.key});

  @override
  ConsumerState<FocusRunningScreen> createState() => _FocusRunningScreenState();
}

class _FocusRunningScreenState extends ConsumerState<FocusRunningScreen>
    with TickerProviderStateMixin {
  late AnimationController _breatheController;
  late AnimationController _particleController;
  int _messageIndex = 0;

  static const _motivationalMessages = [
    '🧠 Deep focus unlocks Deep work',
    '💪 Every second counts — stay strong!',
    '🎯 One task at a time, you got this',
    '🔥 Building your streak, building your future',
    '✨ Consistency beats intensity',
    '⚡ Your future self will thank you',
    '🌟 Small progress is still progress',
    '🚀 You\'re in the zone — don\'t stop!',
  ];

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(focusTimerProvider);
    final uid = FirebaseService.instance.currentUid;
    final session = timerState.session;

    // Guard: if no active session, redirect to dashboard
    if (session == null) {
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
      if (prev?.phase == FocusPhase.focus &&
          (next.phase == FocusPhase.shortBreak ||
              next.phase == FocusPhase.longBreak)) {
        context.go('/focus/break');
      }
      if (next.phase == FocusPhase.completed) {
        context.go('/focus/complete');
      }
    });

    final phaseLabel = switch (timerState.phase) {
      FocusPhase.focus => 'Focus Time',
      FocusPhase.shortBreak => 'Short Break',
      FocusPhase.longBreak => 'Long Break',
      FocusPhase.completed => 'Completed',
    };

    final phaseColor = switch (timerState.phase) {
      FocusPhase.focus => AppColors.primary,
      FocusPhase.shortBreak => AppColors.success,
      FocusPhase.longBreak => AppColors.accent,
      FocusPhase.completed => AppColors.xpGold,
    };

    return PopScope(
      canPop: !session.strictMode,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // Background particles
            AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _FocusParticlePainter(
                    progress: _particleController.value,
                    color: phaseColor,
                  ),
                  size: Size.infinite,
                );
              },
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (!session.strictMode)
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: AppColors.surface,
                                  title: const Text('Cancel Session?',
                                      style: TextStyle(
                                          color: AppColors.textPrimary)),
                                  content: const Text(
                                    'You will lose all progress. Are you sure?',
                                    style: TextStyle(
                                        color: AppColors.textSecondary),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('No'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        if (uid != null) {
                                          ref
                                              .read(
                                                  focusTimerProvider.notifier)
                                              .cancelSession(uid);
                                        }
                                        context.go('/dashboard');
                                      },
                                      child: const Text('Yes, Cancel',
                                          style: TextStyle(
                                              color: AppColors.error)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        else
                          const SizedBox(width: 48),
                        Text(
                          session.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ).animate().fadeIn(),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const Spacer(),

                    // Phase label pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: phaseColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: phaseColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        phaseLabel,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: phaseColor,
                        ),
                      ),
                    ).animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.8, 0.8)),
                    const SizedBox(height: 32),

                    // Timer Ring with breathing glow
                    AnimatedBuilder(
                      animation: _breatheController,
                      builder: (context, child) {
                        final glowIntensity =
                            0.15 + (_breatheController.value * 0.2);
                        final scale =
                            1.0 + (_breatheController.value * 0.02);

                        return Transform.scale(
                          scale: timerState.isPaused ? 1.0 : scale,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: timerState.isPaused
                                  ? []
                                  : [
                                      BoxShadow(
                                        color: phaseColor
                                            .withValues(alpha: glowIntensity),
                                        blurRadius: 60,
                                        spreadRadius: 10,
                                      ),
                                    ],
                            ),
                            child: child,
                          ),
                        );
                      },
                      child: AnimatedProgressRing(
                        progress: timerState.progress,
                        size: 240,
                        strokeWidth: 10,
                        progressColor: phaseColor,
                        gradient: LinearGradient(
                          colors: [
                            phaseColor,
                            phaseColor.withValues(alpha: 0.6),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              Helpers.formatTimerDuration(
                                  timerState.remaining),
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: 2,
                              ),
                            ),
                            Text(
                              'Pomodoro ${timerState.completedPomodoros + 1}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Controls
                    if (!session.strictMode)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Pause/Resume
                          GestureDetector(
                            onTap: () {
                              if (timerState.isPaused) {
                                ref
                                    .read(focusTimerProvider.notifier)
                                    .resume();
                              } else {
                                ref
                                    .read(focusTimerProvider.notifier)
                                    .pause();
                              }
                            },
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    phaseColor,
                                    phaseColor.withValues(alpha: 0.8),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        phaseColor.withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                timerState.isPaused
                                    ? Icons.play_arrow_rounded
                                    : Icons.pause_rounded,
                                size: 36,
                                color: Colors.white,
                              ),
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 200.ms)
                              .scale(begin: const Offset(0.8, 0.8)),
                          const SizedBox(width: 24),
                          // Skip
                          _ControlButton(
                            icon: Icons.skip_next_rounded,
                            onTap: () => ref
                                .read(focusTimerProvider.notifier)
                                .skipPhase(),
                            delay: 300,
                          ),
                          const SizedBox(width: 24),
                          // Complete
                          _ControlButton(
                            icon: Icons.check_rounded,
                            color: AppColors.success,
                            onTap: () {
                              if (uid != null) {
                                ref
                                    .read(focusTimerProvider.notifier)
                                    .completeSession(uid);
                              }
                            },
                            delay: 400,
                          ),
                        ],
                      ),

                    if (timerState.isPaused)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '⏸ PAUSED',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warning,
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                      )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .fadeIn()
                          .then()
                          .fade(
                            begin: 1,
                            end: 0.5,
                            duration: 1200.ms,
                          ),
                    const Spacer(),

                    // XP indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.xpGold.withValues(alpha: 0.1),
                            AppColors.xpGold.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColors.xpGold.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bolt_rounded,
                              color: AppColors.xpGold, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '+${timerState.totalXpEarned} XP',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.xpGold,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                    const SizedBox(height: 16),

                    // Rotating motivational message
                    AnimatedBuilder(
                      animation: _breatheController,
                      builder: (context, child) {
                        final newIdx = (DateTime.now().second ~/ 8) % _motivationalMessages.length;
                        if (newIdx != _messageIndex) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) setState(() => _messageIndex = newIdx);
                          });
                        }
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 600),
                          child: Text(
                            _motivationalMessages[_messageIndex],
                            key: ValueKey(_messageIndex),
                            style: TextStyle(
                              fontSize: 13,
                              color: phaseColor.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w500,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;
  final int delay;

  const _ControlButton({
    required this.icon,
    this.color,
    required this.onTap,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final btnColor = color ?? AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: btnColor.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(
            color: btnColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Icon(icon, size: 28, color: btnColor),
      ),
    ).animate().fadeIn(delay: delay.ms).scale(begin: const Offset(0.8, 0.8));
  }
}

class _FocusParticlePainter extends CustomPainter {
  final double progress;
  final Color color;

  _FocusParticlePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final random = Random(42);

    for (int i = 0; i < 20; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.2 + random.nextDouble() * 0.5;
      final particleSize = 1.0 + random.nextDouble() * 2.0;

      final y = (baseY - (progress * speed * size.height * 0.2)) % size.height;
      final x = baseX + sin(progress * 2 * pi + i) * 10;
      final opacity = 0.05 + random.nextDouble() * 0.15;

      paint.color = color.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FocusParticlePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}
