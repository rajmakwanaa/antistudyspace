import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../providers/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  double _passwordStrength = 0.0;
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _passwordController.addListener(_updatePasswordStrength);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  void _updatePasswordStrength() {
    final password = _passwordController.text;
    double strength = 0;
    if (password.length >= 6) strength += 0.2;
    if (password.length >= 8) strength += 0.15;
    if (password.length >= 12) strength += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.15;
    if (RegExp(r'[a-z]').hasMatch(password)) strength += 0.1;
    if (RegExp(r'\d').hasMatch(password)) strength += 0.15;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.1;
    setState(() => _passwordStrength = strength.clamp(0.0, 1.0));
  }

  Color get _strengthColor {
    if (_passwordStrength < 0.3) return AppColors.error;
    if (_passwordStrength < 0.6) return AppColors.warning;
    if (_passwordStrength < 0.85) return AppColors.info;
    return AppColors.success;
  }

  String get _strengthLabel {
    if (_passwordStrength == 0) return '';
    if (_passwordStrength < 0.3) return 'Weak';
    if (_passwordStrength < 0.6) return 'Fair';
    if (_passwordStrength < 0.85) return 'Good';
    return 'Strong 💪';
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();
    await ref.read(authNotifierProvider.notifier).signUpWithEmail(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next.status == AuthStatus.success) {
        if (mounted) context.go('/dashboard');
      }
      if (next.status == AuthStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        ref.read(authNotifierProvider.notifier).resetState();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              return CustomPaint(
                painter: _SignupBgPainter(progress: _bgController.value),
                size: Size.infinite,
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // Custom AppBar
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
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          // Title
                          Center(
                            child: ShaderMask(
                              shaderCallback: (bounds) =>
                                  const LinearGradient(
                                colors: [AppColors.primary, AppColors.accent],
                              ).createShader(bounds),
                              child: const Text(
                                'Create Account',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                          ).animate().fadeIn().slideY(begin: 0.15),

                          const SizedBox(height: 8),
                          Center(
                            child: const Text(
                              'Start your productivity journey today',
                              style: TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textSecondary),
                            ),
                          ).animate().fadeIn(delay: 100.ms),

                          const SizedBox(height: 28),

                          // Glass Form Card
                          GlassCard(
                            child: Column(
                              children: [
                                // Name
                                TextFormField(
                                  controller: _nameController,
                                  textCapitalization:
                                      TextCapitalization.words,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                    labelText: 'Full Name',
                                    prefixIcon: ShaderMask(
                                      shaderCallback: (bounds) =>
                                          const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.accent
                                        ],
                                      ).createShader(bounds),
                                      child: const Icon(
                                          Icons.person_outlined,
                                          color: Colors.white),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Please enter your name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                // Email
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType:
                                      TextInputType.emailAddress,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: ShaderMask(
                                      shaderCallback: (bounds) =>
                                          const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.accent
                                        ],
                                      ).createShader(bounds),
                                      child: const Icon(
                                          Icons.email_outlined,
                                          color: Colors.white),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    final emailRegex = RegExp(
                                        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
                                    if (!emailRegex.hasMatch(v)) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                // Password
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: ShaderMask(
                                      shaderCallback: (bounds) =>
                                          const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.accent
                                        ],
                                      ).createShader(bounds),
                                      child: const Icon(
                                          Icons.lock_outlined,
                                          color: Colors.white),
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons
                                                .visibility_off_outlined,
                                        color: AppColors.textTertiary,
                                      ),
                                      onPressed: () => setState(() =>
                                          _obscurePassword =
                                              !_obscurePassword),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Please enter a password';
                                    }
                                    if (v.length < 8) {
                                      return 'Password must be at least 8 characters';
                                    }
                                    final hasUpper =
                                        RegExp(r'[A-Z]').hasMatch(v);
                                    final hasLower =
                                        RegExp(r'[a-z]').hasMatch(v);
                                    final hasDigit =
                                        RegExp(r'\d').hasMatch(v);
                                    if (!hasUpper ||
                                        !hasLower ||
                                        !hasDigit) {
                                      return 'Must contain uppercase, lowercase & number';
                                    }
                                    return null;
                                  },
                                ),
                                // Password Strength Meter
                                if (_passwordController.text.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child:
                                              TweenAnimationBuilder<double>(
                                            tween: Tween(
                                                begin: 0,
                                                end: _passwordStrength),
                                            duration: const Duration(
                                                milliseconds: 300),
                                            builder:
                                                (context, value, child) {
                                              return LinearProgressIndicator(
                                                value: value,
                                                backgroundColor:
                                                    AppColors.surfaceLight,
                                                valueColor:
                                                    AlwaysStoppedAnimation(
                                                        _strengthColor),
                                                minHeight: 4,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        _strengthLabel,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _strengthColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 16),
                                // Confirm password
                                TextFormField(
                                  controller:
                                      _confirmPasswordController,
                                  obscureText: true,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: InputDecoration(
                                    labelText: 'Confirm Password',
                                    prefixIcon: ShaderMask(
                                      shaderCallback: (bounds) =>
                                          const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.accent
                                        ],
                                      ).createShader(bounds),
                                      child: const Icon(
                                          Icons.lock_outline_rounded,
                                          color: Colors.white),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v !=
                                        _passwordController.text) {
                                      return 'Passwords do not match';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 200.ms)
                              .slideY(begin: 0.08),

                          const SizedBox(height: 24),

                          // Create Account CTA
                          _GradientButton(
                            onPressed:
                                authState.status == AuthStatus.loading
                                    ? null
                                    : _signup,
                            isLoading:
                                authState.status == AuthStatus.loading,
                            label: 'Create Account',
                          )
                              .animate()
                              .fadeIn(delay: 350.ms)
                              .slideY(begin: 0.1),

                          const SizedBox(height: 24),

                          // Divider
                          Row(
                            children: [
                              Expanded(
                                  child: Container(
                                      height: 0.5,
                                      color: AppColors.glassBorder
                                          .withValues(alpha: 0.5))),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: const Text('or continue with',
                                      style: TextStyle(
                                          color:
                                              AppColors.textTertiary,
                                          fontSize: 12)),
                                ),
                              ),
                              Expanded(
                                  child: Container(
                                      height: 0.5,
                                      color: AppColors.glassBorder
                                          .withValues(alpha: 0.5))),
                            ],
                          ).animate().fadeIn(delay: 450.ms),

                          const SizedBox(height: 24),

                          // Social buttons
                          Row(
                            children: [
                              Expanded(
                                child: _SocialButton(
                                  onPressed: authState.status ==
                                          AuthStatus.loading
                                      ? null
                                      : () => ref
                                          .read(authNotifierProvider
                                              .notifier)
                                          .signInWithGoogle(),
                                  icon: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                    child: const Center(
                                      child: Text('G',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF4285F4),
                                          )),
                                    ),
                                  ),
                                  label: 'Google',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SocialButton(
                                  onPressed: authState.status ==
                                          AuthStatus.loading
                                      ? null
                                      : () =>
                                          context.push('/auth/phone'),
                                  icon: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      gradient:
                                          const LinearGradient(
                                        colors: [
                                          Color(0xFF00E676),
                                          Color(0xFF00BFA5)
                                        ],
                                      ),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                        Icons.phone_rounded,
                                        size: 14,
                                        color: Colors.white),
                                  ),
                                  label: 'Phone',
                                ),
                              ),
                            ],
                          )
                              .animate()
                              .fadeIn(delay: 550.ms)
                              .slideY(begin: 0.08),

                          const SizedBox(height: 32),

                          // Login link
                          Center(
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Already have an account? ',
                                  style: TextStyle(
                                      color:
                                          AppColors.textSecondary,
                                      fontSize: 14),
                                ),
                                GestureDetector(
                                  onTap: () => context.pop(),
                                  child: ShaderMask(
                                    shaderCallback: (bounds) =>
                                        const LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.accent
                                      ],
                                    ).createShader(bounds),
                                    child: const Text(
                                      'Sign In',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: 650.ms),
                          const SizedBox(height: 32),
                        ],
                      ),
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

// ─── Reusable Components ──────────────────────────────────────
class _GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;

  const _GradientButton({
    required this.onPressed,
    this.isLoading = false,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: onPressed != null
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.4),
                    AppColors.accent.withValues(alpha: 0.4),
                  ],
                ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: onPressed != null
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget icon;
  final String label;

  const _SocialButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.glassBorder.withValues(alpha: 0.4),
              width: 0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignupBgPainter extends CustomPainter {
  final double progress;

  _SignupBgPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Accent blob (top left)
    final center1 = Offset(
      size.width * (0.15 + sin(progress * 2 * pi) * 0.08),
      size.height * (0.1 + cos(progress * 2 * pi) * 0.04),
    );
    paint.shader = RadialGradient(
      colors: [
        AppColors.accent.withValues(alpha: 0.12),
        AppColors.accent.withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center1, radius: size.width * 0.4));
    canvas.drawCircle(center1, size.width * 0.4, paint);

    // Primary blob (bottom right)
    final center2 = Offset(
      size.width * (0.85 + cos(progress * 2 * pi + 1) * 0.06),
      size.height * (0.8 + sin(progress * 2 * pi + 1) * 0.04),
    );
    paint.shader = RadialGradient(
      colors: [
        AppColors.primary.withValues(alpha: 0.1),
        AppColors.primary.withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center2, radius: size.width * 0.45));
    canvas.drawCircle(center2, size.width * 0.45, paint);

    // Small particles
    final random = Random(99);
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
          AppColors.accent.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignupBgPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
