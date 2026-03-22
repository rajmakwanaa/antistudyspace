import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firebase_service.dart';
import '../../../providers/app_providers.dart';
import '../providers/focus_provider.dart';

const String _kFocusNotifDismissed = 'focus_notif_banner_dismissed';

class FocusSetupScreen extends ConsumerStatefulWidget {
  const FocusSetupScreen({super.key});

  @override
  ConsumerState<FocusSetupScreen> createState() => _FocusSetupScreenState();
}

class _FocusSetupScreenState extends ConsumerState<FocusSetupScreen>
    with TickerProviderStateMixin {
  final _titleController = TextEditingController(text: 'Focus Session');
  int _focusDuration = AppConstants.defaultFocusDuration;
  int _shortBreak = AppConstants.defaultShortBreak;
  int _longBreak = AppConstants.defaultLongBreak;
  bool _strictMode = false;
  String _selectedSound = 'none';
  late AnimationController _bgController;
  bool _showNotifBanner = true;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    final prefs = ref.read(sharedPreferencesProvider);
    _showNotifBanner = !(prefs.getBool(_kFocusNotifDismissed) ?? false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  void _startSession() {
    final uid = FirebaseService.instance.currentUid;
    if (uid == null) return;
    HapticFeedback.mediumImpact();

    ref.read(focusTimerProvider.notifier).startSession(
      uid: uid,
      title: _titleController.text.trim().isEmpty
          ? 'Focus Session'
          : _titleController.text.trim(),
      focusDuration: _focusDuration,
      shortBreakDuration: _shortBreak,
      longBreakDuration: _longBreak,
      strictMode: _strictMode,
      sound: _selectedSound,
    );

    context.go('/focus/running');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              return CustomPaint(
                painter: _FocusBgPainter(progress: _bgController.value),
                size: Size.infinite,
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // AppBar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight
                                .withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.glassBorder
                                    .withValues(alpha: 0.3)),
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: AppColors.textPrimary, size: 20),
                        ),
                        onPressed: () => context.pop(),
                      ),
                      const SizedBox(width: 8),
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [AppColors.primary, AppColors.accent],
                        ).createShader(bounds),
                        child: const Text(
                          'Focus Setup',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Session Title
                        GlassCard(
                          child: TextFormField(
                            controller: _titleController,
                            style:
                                const TextStyle(color: AppColors.textPrimary),
                            decoration: InputDecoration(
                              labelText: 'Session Title',
                              prefixIcon: ShaderMask(
                                shaderCallback: (bounds) =>
                                    const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.accent
                                  ],
                                ).createShader(bounds),
                                child: const Icon(Icons.edit_rounded,
                                    color: Colors.white),
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ).animate().fadeIn(duration: 300.ms),

                        // Notification permission banner
                        if (_showNotifBanner)
                          Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 4),
                            child: Container(
                              padding: const EdgeInsets.all(12),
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
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.info.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.notifications_rounded,
                                        color: AppColors.info, size: 16),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'Enable notifications to get session reminders & break alerts',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      final prefs = ref.read(sharedPreferencesProvider);
                                      await prefs.setBool(_kFocusNotifDismissed, true);
                                      setState(() => _showNotifBanner = false);
                                    },
                                    child: const Icon(Icons.close_rounded,
                                        size: 16, color: AppColors.textTertiary),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(),
                          ),

                        const SizedBox(height: 16),

                        // Focus Duration
                        _GradientDurationCard(
                          title: 'Focus Duration',
                          icon: Icons.timer_rounded,
                          value: _focusDuration,
                          color: AppColors.primary,
                          accentColor: AppColors.accent,
                          min: AppConstants.minFocusDuration,
                          max: AppConstants.maxFocusDuration,
                          onChanged: (v) =>
                              setState(() => _focusDuration = v),
                        )
                            .animate()
                            .fadeIn(delay: 100.ms)
                            .slideY(begin: 0.05),

                        const SizedBox(height: 12),

                        // Short Break
                        _GradientDurationCard(
                          title: 'Short Break',
                          icon: Icons.coffee_rounded,
                          value: _shortBreak,
                          color: AppColors.success,
                          accentColor: const Color(0xFF00BFA5),
                          min: AppConstants.minBreakDuration,
                          max: AppConstants.maxBreakDuration,
                          onChanged: (v) =>
                              setState(() => _shortBreak = v),
                        )
                            .animate()
                            .fadeIn(delay: 200.ms)
                            .slideY(begin: 0.05),

                        const SizedBox(height: 12),

                        // Long Break
                        _GradientDurationCard(
                          title: 'Long Break',
                          icon: Icons.self_improvement_rounded,
                          value: _longBreak,
                          color: AppColors.accent,
                          accentColor: const Color(0xFF0099CC),
                          min: AppConstants.minBreakDuration,
                          max: AppConstants.maxBreakDuration,
                          onChanged: (v) =>
                              setState(() => _longBreak = v),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms)
                            .slideY(begin: 0.05),

                        const SizedBox(height: 16),

                        // Strict Mode Toggle
                        GlassCard(
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.error
                                          .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                        Icons.lock_rounded,
                                        color: AppColors.error,
                                        size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Strict Mode',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        _strictMode
                                            ? 'Cannot pause or stop 🔒'
                                            : 'Can pause & stop freely',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: _strictMode
                                              ? AppColors.error
                                              : AppColors.textTertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Switch(
                                value: _strictMode,
                                onChanged: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _strictMode = v);
                                },
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 400.ms),

                        const SizedBox(height: 16),

                        // Sound Selection
                        const Text(
                          'Ambient Sound',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: AppConstants.availableSounds.map(
                              (sound) {
                            final selected =
                                sound['id'] == _selectedSound;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() =>
                                    _selectedSound = sound['id']!);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(
                                    milliseconds: 250),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? const LinearGradient(
                                          colors: [
                                            AppColors.primary,
                                            AppColors.accent
                                          ],
                                        )
                                      : null,
                                  color: selected
                                      ? null
                                      : AppColors.surfaceLight,
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? Colors.transparent
                                        : AppColors.glassBorder,
                                    width: 0.5,
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withValues(
                                                    alpha: 0.3),
                                            blurRadius: 10,
                                            offset:
                                                const Offset(0, 4),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(sound['icon']!,
                                        style: const TextStyle(
                                            fontSize: 16)),
                                    const SizedBox(width: 6),
                                    Text(
                                      sound['name']!,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: selected
                                            ? Colors.white
                                            : AppColors
                                                .textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ).animate().fadeIn(delay: 500.ms),

                        const SizedBox(height: 32),

                        // Start Button with glow pulse
                        GestureDetector(
                          onTap: _startSession,
                          child: Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.accent
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.4),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                                BoxShadow(
                                  color: AppColors.accent
                                      .withValues(alpha: 0.2),
                                  blurRadius: 32,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_arrow_rounded,
                                    size: 30, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Start Focus Session',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 600.ms)
                            .slideY(begin: 0.1)
                            .then()
                            .animate(
                              onPlay: (c) => c.repeat(reverse: true),
                            )
                            .scaleXY(
                                begin: 1.0,
                                end: 1.02,
                                duration: 1500.ms),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Gradient Duration Card ──────────────────────────────────
class _GradientDurationCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final int value;
  final Color color;
  final Color accentColor;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _GradientDurationCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.color,
    required this.accentColor,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, accentColor],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$value min',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: color,
              thumbColor: color,
              inactiveTrackColor: color.withValues(alpha: 0.15),
              overlayColor: color.withValues(alpha: 0.1),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 8),
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: (max - min) ~/ 5,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                onChanged(v.toInt());
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Background Painter ──────────────────────────────────────
class _FocusBgPainter extends CustomPainter {
  final double progress;

  _FocusBgPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final center1 = Offset(
      size.width * (0.85 + sin(progress * 2 * pi) * 0.07),
      size.height * (0.1 + cos(progress * 2 * pi) * 0.04),
    );
    paint.shader = RadialGradient(
      colors: [
        AppColors.primary.withValues(alpha: 0.12),
        AppColors.primary.withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center1, radius: size.width * 0.4));
    canvas.drawCircle(center1, size.width * 0.4, paint);

    final center2 = Offset(
      size.width * (0.15 + cos(progress * 2 * pi + 1) * 0.06),
      size.height * (0.85 + sin(progress * 2 * pi + 1) * 0.04),
    );
    paint.shader = RadialGradient(
      colors: [
        AppColors.accent.withValues(alpha: 0.08),
        AppColors.accent.withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center2, radius: size.width * 0.35));
    canvas.drawCircle(center2, size.width * 0.35, paint);

    final random = Random(88);
    for (int i = 0; i < 15; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.3 + random.nextDouble() * 0.7;
      final particleSize = 1.0 + random.nextDouble() * 1.5;
      final y =
          (baseY - (progress * speed * size.height * 0.12)) % size.height;
      final x = baseX + sin(progress * 2 * pi + i) * 8;
      final opacity = 0.05 + random.nextDouble() * 0.1;
      paint.shader = null;
      paint.color =
          AppColors.primary.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FocusBgPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
