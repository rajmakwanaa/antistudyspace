import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../providers/app_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _borderController;

  @override
  void initState() {
    super.initState();
    _borderController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _borderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: userAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error.withValues(alpha: 0.7)),
              const SizedBox(height: 16),
              const Text('Failed to load profile',
                  style: TextStyle(color: AppColors.textPrimary)),
              TextButton(
                onPressed: () => ref.invalidate(currentUserProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (user) {
          if (user == null) return const SizedBox();
          final levelProgress = AppConstants.levelProgress(user.xp);
          final levelTitle = Helpers.getLevelTitle(user.level);

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Custom SliverAppBar with profile header
              SliverToBoxAdapter(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Column(
                      children: [
                        // Top bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.settings_rounded,
                                  color: AppColors.textSecondary),
                              onPressed: () => context.push('/settings'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Avatar with ROTATING gradient ring
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: AnimatedBuilder(
                            animation: _borderController,
                            builder: (context, child) {
                              return Transform.rotate(
                                angle: _borderController.value * 2 * 3.14159,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: SweepGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.accent,
                                        AppColors.xpGold,
                                        AppColors.success,
                                        AppColors.primary,
                                      ],
                                    ),
                                  ),
                                  child: child,
                                ),
                              );
                            },
                            child: CircleAvatar(
                              radius: 48,
                              backgroundColor: AppColors.surface,
                              child: Text(
                                user.name.isNotEmpty
                                    ? user.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        )
                            .animate()
                            .scale(
                                duration: 600.ms, curve: Curves.elasticOut)
                            .fadeIn(),
                        const SizedBox(height: 16),

                        // Name & email
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textTertiary,
                          ),
                        ).animate().fadeIn(delay: 150.ms),
                        if (user.bio != null && user.bio!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            user.bio!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => context.push('/profile/edit'),
                          icon: const Icon(Icons.edit_rounded, size: 16),
                          label: const Text('Edit Profile'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ).animate().fadeIn(delay: 200.ms),
                      ],
                    ),
                  ),
                ),
              ),

              // Level Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: GlassCard(
                    gradient: AppColors.cardGradient,
                    child: Row(
                      children: [
                        AnimatedProgressRing(
                          progress: levelProgress,
                          size: 64,
                          strokeWidth: 5,
                          gradient: AppColors.xpGradient,
                          child: Text(
                            '${user.level}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.xpGold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                levelTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.bolt_rounded,
                                      size: 14, color: AppColors.xpGold),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${user.xp} XP total',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: levelProgress),
                                  duration: const Duration(milliseconds: 1200),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, child) {
                                    return LinearProgressIndicator(
                                      value: value,
                                      backgroundColor: AppColors.surfaceLight,
                                      valueColor: const AlwaysStoppedAnimation(
                                          AppColors.xpGold),
                                      minHeight: 5,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.05),
                ),
              ),

              // Stats Grid
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _ProfileStat(
                            label: 'Focus Time',
                            value: Helpers.formatDuration(
                                user.totalFocusMinutes),
                            icon: Icons.timer_rounded,
                            color: AppColors.primary,
                            delay: 300,
                          ),
                          const SizedBox(width: 12),
                          _ProfileStat(
                            label: 'Sessions',
                            value: '${user.completedSessions}',
                            icon: Icons.check_circle_rounded,
                            color: AppColors.success,
                            delay: 350,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _ProfileStat(
                            label: 'Current Streak',
                            value: '${user.currentStreak}d',
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.streakOrange,
                            delay: 400,
                          ),
                          const SizedBox(width: 12),
                          _ProfileStat(
                            label: 'Longest Streak',
                            value: '${user.longestStreak}d',
                            icon: Icons.emoji_events_rounded,
                            color: AppColors.xpGold,
                            delay: 450,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Quick Links
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Links',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ).animate().fadeIn(delay: 500.ms),
                      const SizedBox(height: 12),
                      _ProfileLink(
                        icon: Icons.history_rounded,
                        label: 'Focus History',
                        onTap: () => context.push('/focus/history'),
                        delay: 550,
                      ),
                      _ProfileLink(
                        icon: Icons.leaderboard_rounded,
                        label: 'Leaderboard',
                        onTap: () => context.push('/leaderboard'),
                        delay: 600,
                      ),
                      _ProfileLink(
                        icon: Icons.emoji_events_rounded,
                        label: 'Achievements',
                        onTap: () => context.push('/achievements'),
                        delay: 650,
                      ),
                      _ProfileLink(
                        icon: Icons.analytics_rounded,
                        label: 'Analytics',
                        onTap: () => context.push('/analytics'),
                        delay: 700,
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom spacing for nav bar
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final int delay;

  const _ProfileStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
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
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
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
      ).animate().fadeIn(delay: delay.ms).slideY(begin: 0.1),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int delay;

  const _ProfileLink({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.textSecondary, size: 20),
        ),
        title: Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded,
            color: AppColors.textTertiary, size: 20),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: AppColors.surfaceLight.withValues(alpha: 0.5),
      ),
    ).animate().fadeIn(delay: delay.ms).slideX(begin: 0.05);
  }
}
