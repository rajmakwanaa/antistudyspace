import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../providers/app_providers.dart';


class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

const String _kPermBannerDismissedKey = 'dashboard_perm_banner_dismissed';

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  bool _showPermBanner = true;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    final prefs = ref.read(sharedPreferencesProvider);
    _showPermBanner = !(prefs.getBool(_kPermBannerDismissedKey) ?? false);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: userAsync.when(
        loading: () => const _DashboardSkeleton(),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error.withValues(alpha: 0.7)),
              const SizedBox(height: 16),
              const Text('Failed to load dashboard',
                  style: TextStyle(color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(currentUserProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (user) {
          if (user == null) {
            return const _DashboardSkeleton();
          }

          final greeting = Helpers.getGreeting();
          final levelProgress = AppConstants.levelProgress(user.xp);
          final dailyProgress = user.dailyGoalMinutes > 0
              ? (user.totalFocusMinutes / user.dailyGoalMinutes).clamp(0.0, 1.0)
              : 0.0;
          final quote = Helpers.getRandomQuote(AppConstants.motivationalQuotes);

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () async {
              ref.invalidate(currentUserProvider);
              // Wait for the new data to arrive
              await ref.read(currentUserProvider.future);
            },
            child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // Animated Header
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    // Animated gradient blob
                    AnimatedBuilder(
                      animation: _bgController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: _GradientBlobPainter(
                            progress: _bgController.value,
                          ),
                          size: const Size(double.infinity, 280),
                        );
                      },
                    ),
                    // Header content
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // Avatar with glow
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.3),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppColors.primary
                                        .withValues(alpha: 0.2),
                                    child: Text(
                                      user.name.isNotEmpty
                                          ? user.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                )
                                    .animate()
                                    .scale(
                                        duration: 500.ms,
                                        curve: Curves.elasticOut),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$greeting! 👋',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        user.name,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  )
                                      .animate()
                                      .fadeIn(duration: 400.ms)
                                      .slideX(begin: -0.05),
                                ),
                                // Streak Badge
                                if (user.currentStreak > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [
                                        AppColors.streakOrange
                                            .withValues(alpha: 0.2),
                                        AppColors.streakOrange
                                            .withValues(alpha: 0.1),
                                      ]),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: AppColors.streakOrange
                                              .withValues(alpha: 0.3)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text('🔥',
                                            style: TextStyle(fontSize: 14)),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${user.currentStreak}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.streakOrange,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                      .animate()
                                      .fadeIn(delay: 300.ms)
                                      .shake(delay: 800.ms, hz: 2, duration: 400.ms),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // XP Level Bar
                            GlassCard(
                              child: Row(
                                children: [
                                  AnimatedProgressRing(
                                    progress: levelProgress,
                                    size: 52,
                                    strokeWidth: 4,
                                    gradient: AppColors.xpGradient,
                                    child: Text(
                                      '${user.level}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.xpGold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          Helpers.getLevelTitle(user.level),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.bolt_rounded,
                                                size: 14,
                                                color: AppColors.xpGold),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${user.xp} XP',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textTertiary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: levelProgress,
                                            backgroundColor:
                                                AppColors.surfaceLight,
                                            valueColor:
                                                const AlwaysStoppedAnimation(
                                                    AppColors.xpGold),
                                            minHeight: 4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.05),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Permission banner
              if (_showPermBanner)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.info.withValues(alpha: 0.1),
                            AppColors.info.withValues(alpha: 0.03),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.info.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.info.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.notifications_active_rounded,
                                color: AppColors.info, size: 18),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Enable Notifications',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: AppColors.textPrimary)),
                                Text(
                                    'Get reminders for focus sessions & streak updates',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              final prefs = ref.read(sharedPreferencesProvider);
                              await prefs.setBool(_kPermBannerDismissedKey, true);
                              setState(() => _showPermBanner = false);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.close_rounded,
                                  size: 16, color: AppColors.textTertiary),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.05),
                  ),
                ),

              // Daily Goal Progress
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: GlassCard(
                    gradient: AppColors.cardGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Daily Goal',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${Helpers.formatDuration(user.totalFocusMinutes)} / ${Helpers.formatDuration(user.dailyGoalMinutes)}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: dailyProgress),
                            duration: const Duration(milliseconds: 1000),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return LinearProgressIndicator(
                                value: value,
                                backgroundColor: AppColors.surfaceLight,
                                valueColor: AlwaysStoppedAnimation(
                                  dailyProgress >= 1.0
                                      ? AppColors.success
                                      : AppColors.primary,
                                ),
                                minHeight: 8,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          dailyProgress >= 1.0
                              ? '🎉 Goal achieved! Keep going!'
                              : '${(dailyProgress * 100).toInt()}% complete — you got this!',
                          style: TextStyle(
                            fontSize: 12,
                            color: dailyProgress >= 1.0
                                ? AppColors.success
                                : AppColors.textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05),
                ),
              ),

              // Stats Grid
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: _AnimatedStatCard(
                          icon: Icons.timer_rounded,
                          label: 'Focus Time',
                          value: Helpers.formatDuration(user.totalFocusMinutes),
                          color: AppColors.primary,
                          delay: 350,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _AnimatedStatCard(
                          icon: Icons.check_circle_rounded,
                          label: 'Sessions',
                          value: '${user.completedSessions}',
                          color: AppColors.success,
                          delay: 400,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _AnimatedStatCard(
                          icon: Icons.local_fire_department_rounded,
                          label: 'Streak',
                          value: '${user.currentStreak}d',
                          color: AppColors.streakOrange,
                          delay: 450,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionCard(
                              icon: Icons.play_arrow_rounded,
                              label: 'Start Focus',
                              gradient: AppColors.primaryGradient,
                              onTap: () => context.go('/focus/setup'),
                              delay: 550,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickActionCard(
                              icon: Icons.groups_rounded,
                              label: 'Study Room',
                              gradient: AppColors.accentGradient,
                              onTap: () => context.go('/rooms'),
                              delay: 600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionCard(
                              icon: Icons.leaderboard_rounded,
                              label: 'Leaderboard',
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.xpGold,
                                  AppColors.xpGold.withValues(alpha: 0.7),
                                ],
                              ),
                              onTap: () => context.push('/leaderboard'),
                              delay: 650,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickActionCard(
                              icon: Icons.emoji_events_rounded,
                              label: 'Achievements',
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.success,
                                  AppColors.success.withValues(alpha: 0.7),
                                ],
                              ),
                              onTap: () => context.push('/achievements'),
                              delay: 700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Motivational Quote
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.08),
                          AppColors.accent.withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) =>
                                  const LinearGradient(
                                colors: [AppColors.primary, AppColors.accent],
                              ).createShader(bounds),
                              child: const Icon(Icons.format_quote_rounded,
                                  size: 24, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Daily Motivation',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          quote,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.05),
                ),
              ),

              // Bottom spacing for nav bar
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
            ),
          );
        },
      ),
    );
  }
}

// Animated stat card with entrance animation
class _AnimatedStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final int delay;

  const _AnimatedStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder, width: 0.5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay.ms).slideY(begin: 0.1);
  }
}

class _QuickActionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;
  final int delay;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
    required this.delay,
  });

  @override
  State<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<_QuickActionCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.95),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: (widget.gradient as LinearGradient)
                    .colors
                    .first
                    .withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: Colors.white, size: 24),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: widget.delay.ms)
        .slideY(begin: 0.1, duration: 400.ms);
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            height: 280,
            decoration: const BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32))),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(width: 56, height: 56, decoration: const BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle)),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(width: 80, height: 12, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(4))),
                            const SizedBox(height: 8),
                            Container(width: 140, height: 20, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(4))),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Container(width: 100, height: 100, decoration: const BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle)),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(width: 100, height: 14, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(4))),
                            const SizedBox(height: 8),
                            Container(width: 60, height: 24, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(4))),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, color: Colors.white24),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Expanded(child: Container(height: 120, decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(24))).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, color: Colors.white24)),
                  const SizedBox(width: 16),
                  Expanded(child: Container(height: 120, decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(24))).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, color: Colors.white24)),
                ],
              ),
              const SizedBox(height: 24),
              Container(height: 160, decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(24))).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, color: Colors.white24),
            ]),
          ),
        ),
      ],
    );
  }
}

class _GradientBlobPainter extends CustomPainter {
  final double progress;

  _GradientBlobPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Primary blob
    final center1 = Offset(
      size.width * (0.3 + sin(progress * 2 * pi) * 0.1),
      size.height * (0.4 + cos(progress * 2 * pi) * 0.1),
    );
    paint.shader = RadialGradient(
      colors: [
        AppColors.primary.withValues(alpha: 0.12),
        AppColors.primary.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: center1, radius: size.width * 0.5));
    canvas.drawCircle(center1, size.width * 0.5, paint);

    // Accent blob
    final center2 = Offset(
      size.width * (0.7 + cos(progress * 2 * pi + 1) * 0.1),
      size.height * (0.3 + sin(progress * 2 * pi + 1) * 0.1),
    );
    paint.shader = RadialGradient(
      colors: [
        AppColors.accent.withValues(alpha: 0.08),
        AppColors.accent.withValues(alpha: 0.0),
      ],
    ).createShader(Rect.fromCircle(center: center2, radius: size.width * 0.4));
    canvas.drawCircle(center2, size.width * 0.4, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBlobPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
