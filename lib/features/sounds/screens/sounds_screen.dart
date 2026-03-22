import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/widgets/glass_card.dart';

class SoundsScreen extends ConsumerStatefulWidget {
  const SoundsScreen({super.key});

  @override
  ConsumerState<SoundsScreen> createState() => _SoundsScreenState();
}

class _SoundsScreenState extends ConsumerState<SoundsScreen>
    with TickerProviderStateMixin {
  String? _playingId;
  final _audio = AudioService.instance;
  late AnimationController _eqController;

  @override
  void initState() {
    super.initState();
    _eqController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _audio.stopSound();
    _eqController.dispose();
    super.dispose();
  }

  void _toggleSound(String id) async {
    if (_playingId == id) {
      await _audio.stopSound();
      setState(() => _playingId = null);
    } else {
      await _audio.stopSound();
      if (id != 'none') {
        await _audio.playSound(id);
        setState(() => _playingId = id);
      } else {
        setState(() => _playingId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
          ).createShader(bounds),
          child: const Text(
            'Focus Sounds',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // Header card
          GlassCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.accent],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.headphones_rounded,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ambient Sounds',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary)),
                      Text('Preview and choose sounds for focus sessions',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(),

          const SizedBox(height: 16),

          ...AppConstants.availableSounds.asMap().entries.map((entry) {
            final index = entry.key;
            final sound = entry.value;
            final isPlaying = _playingId == sound['id'];

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                gradient: isPlaying
                    ? LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.12),
                          AppColors.accent.withValues(alpha: 0.06),
                        ],
                      )
                    : null,
                color: isPlaying ? null : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: isPlaying
                        ? AppColors.primary.withValues(alpha: 0.4)
                        : AppColors.glassBorder,
                    width: isPlaying ? 1.5 : 0.5),
                boxShadow: isPlaying
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isPlaying
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(sound['icon']!,
                        style: const TextStyle(fontSize: 22)),
                  ),
                ),
                title: Text(sound['name']!,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isPlaying
                            ? AppColors.primary
                            : AppColors.textPrimary)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated equalizer bars
                    if (isPlaying)
                      AnimatedBuilder(
                        animation: _eqController,
                        builder: (context, child) {
                          return Row(
                            children: List.generate(4, (i) {
                              final height = 6.0 +
                                  14.0 *
                                      sin(_eqController.value * pi +
                                          i * 0.8)
                                          .abs();
                              return Container(
                                width: 3,
                                height: height,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      AppColors.primary,
                                      AppColors.accent
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _toggleSound(sound['id']!),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: isPlaying
                              ? const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.accent
                                  ],
                                )
                              : null,
                          color: isPlaying ? null : AppColors.surfaceVariant,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isPlaying
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded,
                          color: isPlaying
                              ? Colors.white
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
                onTap: () => _toggleSound(sound['id']!),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ).animate().fadeIn(delay: (80 * index).ms).slideX(begin: 0.03);
          }),
        ],
      ),
    );
  }
}
