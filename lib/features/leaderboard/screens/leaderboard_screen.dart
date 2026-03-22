import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../leaderboard/providers/leaderboard_provider.dart';
import '../../../core/services/firebase_service.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(weeklyLeaderboardProvider);
    final uid = FirebaseService.instance.currentUid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.xpGold, AppColors.streakOrange],
          ).createShader(bounds),
          child: const Text('Weekly Leaderboard',
              style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
      body: leaderboardAsync.when(
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 8,
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.glassBorder, width: 0.5),
              ),
              child: Row(
                children: [
                  Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Container(width: 40, height: 40, decoration: const BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(width: 120, height: 14, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(4))),
                        const SizedBox(height: 8),
                        Container(width: 80, height: 10, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(4))),
                      ],
                    ),
                  ),
                  Container(width: 40, height: 16, decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(4))),
                ],
              ),
            ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1200.ms, color: Colors.white24);
          },
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.error.withValues(alpha: 0.7)),
              const SizedBox(height: 16),
              const Text('Failed to load leaderboard',
                  style: TextStyle(color: AppColors.textPrimary)),
              TextButton(
                onPressed: () => ref.invalidate(weeklyLeaderboardProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (entries) {
          if (entries.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.leaderboard_rounded,
              title: 'No Entries Yet',
              subtitle: 'Complete focus sessions to appear on the leaderboard',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final isMe = entry.uid == uid;
              final isTop3 = index < 3;

              // Top 3 podium colors
              final rankColors = [
                AppColors.xpGold,
                const Color(0xFFC0C0C0),
                const Color(0xFFCD7F32),
              ];
              final rankColor = isTop3
                  ? rankColors[index]
                  : AppColors.textTertiary;

              // Top 3 medal emojis
              final medals = ['👑', '🥈', '🥉'];

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isMe
                      ? AppColors.primary.withValues(alpha: 0.1)
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isMe
                        ? AppColors.primary.withValues(alpha: 0.3)
                        : isTop3
                            ? rankColor.withValues(alpha: 0.2)
                            : AppColors.glassBorder,
                    width: isMe ? 1.5 : isTop3 ? 1 : 0.5,
                  ),
                  boxShadow: isTop3
                      ? [
                          BoxShadow(
                            color: rankColor.withValues(alpha: 0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  children: [
                    // Rank badge
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: isTop3
                            ? LinearGradient(
                                colors: [
                                  rankColor,
                                  rankColor.withValues(alpha: 0.7),
                                ],
                              )
                            : null,
                        color: isTop3
                            ? null
                            : rankColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isTop3
                            ? Text(medals[index],
                                style: const TextStyle(fontSize: 16))
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isTop3
                                      ? Colors.white
                                      : rankColor,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Avatar
                    Container(
                      decoration: isMe
                          ? BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.3),
                                  blurRadius: 8,
                                ),
                              ],
                            )
                          : null,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: isMe
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : AppColors.surfaceVariant,
                        child: Text(
                          entry.name.isNotEmpty
                              ? entry.name[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isMe
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Name & level
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  entry.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isMe
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                    fontSize: 14,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isMe) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'YOU',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            'Lv${entry.level} • ${entry.totalFocusMinutes}min',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // XP
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.bolt_rounded,
                                size: 14, color: AppColors.xpGold),
                            const SizedBox(width: 2),
                            Text(
                              '${entry.xp}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.xpGold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          'XP',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (40 * index).ms).slideX(begin: 0.05);
            },
          );
        },
      ),
    );
  }
}
