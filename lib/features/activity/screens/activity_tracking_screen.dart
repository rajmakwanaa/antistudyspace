import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../providers/activity_provider.dart';

class ActivityTrackingScreen extends ConsumerWidget {
  const ActivityTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(activityStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
          ).createShader(bounds),
          child: const Text(
            'Activity',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: activitiesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              Text('Error: $e',
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(activityStreamProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (activities) {
          if (activities.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.timeline_rounded,
              title: 'No Activity Yet',
              subtitle: 'Start a focus session to begin tracking',
            );
          }

          final focusMinutes = activities
              .where((a) => a.type == 'focus')
              .fold<int>(0, (sum, a) => sum + a.durationMinutes);
          final distractionMinutes = activities
              .where((a) => a.type == 'distraction')
              .fold<int>(0, (sum, a) => sum + a.durationMinutes);
          final score = Helpers.calculateProductivityScore(
              focusMinutes, distractionMinutes);
          final totalSessions =
              activities.where((a) => a.type == 'focus').length;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Card with gradient accent
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withValues(alpha: 0.08),
                        AppColors.accent.withValues(alpha: 0.04),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border:
                        Border.all(color: AppColors.glassBorder, width: 0.5),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.accent],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.insights_rounded,
                                color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "Today's Summary",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _SummaryItem(
                            label: 'Focus',
                            value: Helpers.formatDuration(focusMinutes),
                            color: AppColors.primary,
                            icon: Icons.timer_rounded,
                          ),
                          const SizedBox(width: 12),
                          _SummaryItem(
                            label: 'Distraction',
                            value:
                                Helpers.formatDuration(distractionMinutes),
                            color: AppColors.error,
                            icon: Icons.phone_android_rounded,
                          ),
                          const SizedBox(width: 12),
                          _SummaryItem(
                            label: 'Sessions',
                            value: '$totalSessions',
                            color: AppColors.accent,
                            icon: Icons.repeat_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Score bar
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Productivity Score',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Helpers
                                            .getProductivityColor(score)
                                            .withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        Helpers.getProductivityLabel(score),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Helpers
                                              .getProductivityColor(score),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0, end: score / 100),
                                    duration:
                                        const Duration(milliseconds: 800),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, value, child) {
                                      return LinearProgressIndicator(
                                        value: value,
                                        backgroundColor:
                                            AppColors.surfaceLight,
                                        valueColor:
                                            AlwaysStoppedAnimation(
                                          Helpers.getProductivityColor(
                                              score),
                                        ),
                                        minHeight: 8,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            '${score.toInt()}%',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Helpers.getProductivityColor(score),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),

                const SizedBox(height: 24),

                // Weekly Heatmap
                _WeeklyHeatmap(activities: activities)
                    .animate()
                    .fadeIn(delay: 200.ms)
                    .slideY(begin: 0.05),

                const SizedBox(height: 24),

                // Timeline Header
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [AppColors.primary, AppColors.accent],
                      ).createShader(bounds),
                      child: const Icon(Icons.timeline_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Activity Timeline',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 12),

                // Timeline
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activities.length,
                  itemBuilder: (context, index) {
                    final activity = activities[index];
                    final isFocus = activity.type == 'focus';
                    final color =
                        isFocus ? AppColors.primary : AppColors.error;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Timeline dot + line
                        Column(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                gradient: isFocus
                                    ? const LinearGradient(colors: [
                                        AppColors.primary,
                                        AppColors.accent
                                      ])
                                    : LinearGradient(colors: [
                                        AppColors.error,
                                        AppColors.error
                                            .withValues(alpha: 0.7)
                                      ]),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                            if (index < activities.length - 1)
                              Container(
                                width: 2,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      color.withValues(alpha: 0.4),
                                      AppColors.glassBorder,
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: color.withValues(alpha: 0.15),
                                  width: 0.5),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: color
                                            .withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(7),
                                      ),
                                      child: Icon(
                                        isFocus
                                            ? Icons.timer_rounded
                                            : Icons
                                                .phone_android_rounded,
                                        size: 14,
                                        color: color,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      activity.appName ??
                                          (isFocus
                                              ? 'Focus Session'
                                              : 'Distraction'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: color
                                            .withValues(alpha: 0.12),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${activity.durationMinutes}min',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  Helpers.formatTime(activity.timestamp),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: (400 + 40 * index).ms);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── Weekly Heatmap ──────────────────────────────────────────
class _WeeklyHeatmap extends StatelessWidget {
  final List<dynamic> activities;

  const _WeeklyHeatmap({required this.activities});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final dayActivities = activities.where((a) {
        final ts = a.timestamp as DateTime;
        return ts.year == day.year &&
            ts.month == day.month &&
            ts.day == day.day &&
            a.type == 'focus';
      });
      final totalMinutes =
          dayActivities.fold<int>(0, (int sum, a) => sum + (a.durationMinutes as int));
      return {'day': day, 'minutes': totalMinutes};
    });

    int maxVal = 1;
    for (final d in days) {
      final m = d['minutes'] as int;
      if (m > maxVal) maxVal = m;
    }
    if (maxVal > 999) maxVal = 999;

    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.calendar_today_rounded,
                    color: AppColors.success, size: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                'This Week',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.asMap().entries.map((entry) {
              final i = entry.key;
              final d = entry.value;
              final minutes = d['minutes'] as int;
              final day = d['day'] as DateTime;
              final intensity = (minutes / maxVal).clamp(0.0, 1.0);
              final isToday = day.day == now.day &&
                  day.month == now.month &&
                  day.year == now.year;

              return Expanded(
                child: Column(
                  children: [
                    // Bar
                    Container(
                      height: 60,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: intensity),
                          duration: Duration(milliseconds: 400 + i * 80),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Container(
                              width: double.infinity,
                              height: 8 + (52 * value),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    AppColors.primary,
                                    AppColors.accent
                                        .withValues(alpha: 0.6 + value * 0.4),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(6),
                                boxShadow: value > 0.3
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withValues(alpha: value * 0.3),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : [],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dayLabels[day.weekday - 1],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight:
                            isToday ? FontWeight.w800 : FontWeight.w500,
                        color: isToday
                            ? AppColors.primary
                            : AppColors.textTertiary,
                      ),
                    ),
                    if (minutes > 0)
                      Text(
                        '${minutes}m',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary
                              .withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Summary Item ────────────────────────────────────────────
class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
