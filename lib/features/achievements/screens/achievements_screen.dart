import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../providers/app_providers.dart';
import '../providers/achievement_provider.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievements = ref.watch(achievementsProvider);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.xpGold, Color(0xFFFF8C00)],
          ).createShader(bounds),
          child: const Text(
            'Achievements',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          // Count unlocked
          int unlockedCount = 0;
          if (user != null) {
            for (final ach in achievements) {
              bool unlocked = false;
              switch (ach.ruleType) {
                case 'sessions_completed':
                  unlocked = user.completedSessions >= ach.ruleValue;
                  break;
                case 'streak':
                  unlocked = user.longestStreak >= ach.ruleValue;
                  break;
                case 'total_minutes':
                  unlocked = user.totalFocusMinutes >= ach.ruleValue;
                  break;
                case 'level':
                  unlocked = user.level >= ach.ruleValue;
                  break;
                default:
                  break;
              }
              if (unlocked) unlockedCount++;
            }
          }

          return Column(
            children: [
              // Progress header
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.xpGold.withValues(alpha: 0.1),
                      const Color(0xFFFF8C00).withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.xpGold.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.xpGold, Color(0xFFFF8C00)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.emoji_events_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$unlockedCount / ${achievements.length} Unlocked',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                  begin: 0,
                                  end: achievements.isNotEmpty
                                      ? unlockedCount / achievements.length
                                      : 0),
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return LinearProgressIndicator(
                                  value: value,
                                  backgroundColor: AppColors.surfaceLight,
                                  valueColor: const AlwaysStoppedAnimation(
                                      AppColors.xpGold),
                                  minHeight: 6,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.05),

              const SizedBox(height: 8),

              // Achievement list
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: achievements.length,
                  itemBuilder: (context, index) {
                    final ach = achievements[index];
                    bool unlocked = false;
                    double progress = 0;
                    int current = 0;

                    if (user != null) {
                      switch (ach.ruleType) {
                        case 'sessions_completed':
                          unlocked =
                              user.completedSessions >= ach.ruleValue;
                          current = user.completedSessions;
                          break;
                        case 'streak':
                          unlocked =
                              user.longestStreak >= ach.ruleValue;
                          current = user.longestStreak;
                          break;
                        case 'total_minutes':
                          unlocked =
                              user.totalFocusMinutes >= ach.ruleValue;
                          current = user.totalFocusMinutes;
                          break;
                        case 'level':
                          unlocked = user.level >= ach.ruleValue;
                          current = user.level;
                          break;
                        default:
                          break;
                      }
                      progress = (current / ach.ruleValue).clamp(0.0, 1.0);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        borderColor: unlocked
                            ? AppColors.xpGold.withValues(alpha: 0.5)
                            : null,
                        gradient: unlocked
                            ? const LinearGradient(
                                colors: [
                                  Color(0x1AFFD700),
                                  Color(0x0DFF8C00)
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                // Icon with grayscale filter for locked
                                ColorFiltered(
                                  colorFilter: unlocked
                                      ? const ColorFilter.mode(
                                          Colors.transparent,
                                          BlendMode.multiply)
                                      : const ColorFilter.matrix([
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0, 0, 0, 0.5, 0,
                                        ]),
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: unlocked
                                          ? AppColors.xpGold
                                              .withValues(alpha: 0.2)
                                          : AppColors.surfaceLight,
                                      borderRadius:
                                          BorderRadius.circular(14),
                                    ),
                                    child: Center(
                                      child: Text(ach.icon,
                                          style: const TextStyle(
                                              fontSize: 24)),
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
                                        ach.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                          color: unlocked
                                              ? AppColors.textPrimary
                                              : AppColors.textTertiary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        ach.description,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: unlocked
                                              ? AppColors.textSecondary
                                              : AppColors.textTertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    Icon(
                                      unlocked
                                          ? Icons.check_circle_rounded
                                          : Icons
                                              .lock_outline_rounded,
                                      color: unlocked
                                          ? AppColors.success
                                          : AppColors.textTertiary,
                                      size: 22,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '+${ach.xpReward} XP',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: unlocked
                                            ? AppColors.xpGold
                                            : AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            // Progress bar for locked achievements
                            if (!unlocked) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(3),
                                      child:
                                          TweenAnimationBuilder<double>(
                                        tween: Tween(
                                            begin: 0, end: progress),
                                        duration:
                                            const Duration(milliseconds: 600),
                                        builder:
                                            (context, value, child) {
                                          return LinearProgressIndicator(
                                            value: value,
                                            backgroundColor:
                                                AppColors.surfaceLight,
                                            valueColor:
                                                const AlwaysStoppedAnimation(
                                                    AppColors
                                                        .textTertiary),
                                            minHeight: 4,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '$current / ${ach.ruleValue}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: (40 * index).ms);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
