import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _controller = PageController();
  int _currentPage = 0;
  late AnimationController _bgController;

  final _pages = const [
    _OnboardingPage(
      icon: Icons.psychology_rounded,
      title: 'AI-Powered Focus',
      subtitle: 'Smart Pomodoro timer with AI coaching that adapts to your study patterns',
      gradient: [Color(0xFF6C63FF), Color(0xFF5B54E8)],
      emoji: '🧠',
    ),
    _OnboardingPage(
      icon: Icons.block_rounded,
      title: 'App Blocker',
      subtitle: 'Block distracting apps during focus sessions. Stay in the zone!',
      gradient: [Color(0xFFFF6B6B), Color(0xFFEE5A6F)],
      emoji: '🛡️',
    ),
    _OnboardingPage(
      icon: Icons.groups_rounded,
      title: 'Study Rooms',
      subtitle: 'Join virtual rooms with friends and study together in real-time',
      gradient: [Color(0xFF00D2FF), Color(0xFF3A7BD5)],
      emoji: '🤝',
    ),
    _OnboardingPage(
      icon: Icons.emoji_events_rounded,
      title: 'Gamified Progress',
      subtitle: 'Earn XP, level up, unlock achievements, and compete on leaderboards',
      gradient: [Color(0xFFFFD93D), Color(0xFFFF9A00)],
      emoji: '🏆',
    ),
    _OnboardingPage(
      icon: Icons.analytics_rounded,
      title: 'Track Everything',
      subtitle: 'Detailed analytics, streaks, and insights to optimize your study habits',
      gradient: [Color(0xFF00E5FF), Color(0xFF00BCD4)],
      emoji: '📊',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_complete', true);
    } catch (e) {
      debugPrint('⚠️ Failed to save onboarding status: $e');
    }
    if (mounted) context.go('/auth/login');
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_currentPage];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              return CustomPaint(
                painter: _OnboardingBgPainter(
                  progress: _bgController.value,
                  color: Color.lerp(
                    page.gradient[0],
                    AppColors.primary,
                    0.5,
                  ) ?? AppColors.primary,
                ),
                size: Size.infinite,
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // Skip button
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      _currentPage == _pages.length - 1 ? '' : 'Skip',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                // Page content
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, index) {
                      final p = _pages[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Icon with glow
                            Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: p.gradient,
                                ),
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.gradient[0].withValues(alpha: 0.4),
                                    blurRadius: 40,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Icon(
                                p.icon,
                                size: 56,
                                color: Colors.white,
                              ),
                            )
                                .animate(key: ValueKey('icon$index'))
                                .scale(
                                  begin: const Offset(0.7, 0.7),
                                  duration: 600.ms,
                                  curve: Curves.elasticOut,
                                )
                                .fadeIn(duration: 400.ms),
                            const SizedBox(height: 16),
                            Text(p.emoji,
                                    style: const TextStyle(fontSize: 40))
                                .animate(key: ValueKey('emoji$index'))
                                .fadeIn(delay: 200.ms)
                                .then()
                                .shake(hz: 2, duration: 400.ms, delay: 200.ms),
                            const SizedBox(height: 32),
                            Text(
                              p.title,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            )
                                .animate(key: ValueKey('title$index'))
                                .fadeIn(delay: 150.ms, duration: 400.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 16),
                            Text(
                              p.subtitle,
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            )
                                .animate(key: ValueKey('sub$index'))
                                .fadeIn(delay: 300.ms, duration: 400.ms)
                                .slideY(begin: 0.15),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Page indicator + buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                  child: Column(
                    children: [
                      // Dot indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _pages.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _currentPage ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? AppColors.primary
                                  : AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: i == _currentPage
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.4),
                                        blurRadius: 8,
                                      ),
                                    ]
                                  : [],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Action button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentPage == _pages.length - 1) {
                              _completeOnboarding();
                            } else {
                              _controller.nextPage(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeOutCubic,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 8,
                            shadowColor: AppColors.primary.withValues(alpha: 0.4),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentPage == _pages.length - 1
                                    ? 'Get Started 🚀'
                                    : 'Next',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              if (_currentPage < _pages.length - 1) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward_rounded,
                                    color: Colors.white, size: 20),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradient;
  final String emoji;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.emoji,
  });
}

class _OnboardingBgPainter extends CustomPainter {
  final double progress;
  final Color color;

  _OnboardingBgPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      final offset = Offset(
        size.width * (0.2 + i * 0.15 + sin(progress * 2 * pi + i) * 0.05),
        size.height * (0.3 + i * 0.1 + cos(progress * 2 * pi + i * 0.5) * 0.05),
      );
      paint.shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.04 + i * 0.01),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: offset, radius: 120 + i * 30));
      canvas.drawCircle(offset, 120 + i * 30, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingBgPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
