import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../providers/auth_provider.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+91';
  late AnimationController _bgController;

  final List<Map<String, String>> _countryCodes = [
    {'code': '+91', 'country': '🇮🇳 India'},
    {'code': '+1', 'country': '🇺🇸 USA'},
    {'code': '+44', 'country': '🇬🇧 UK'},
    {'code': '+971', 'country': '🇦🇪 UAE'},
    {'code': '+61', 'country': '🇦🇺 Australia'},
    {'code': '+81', 'country': '🇯🇵 Japan'},
    {'code': '+86', 'country': '🇨🇳 China'},
    {'code': '+49', 'country': '🇩🇪 Germany'},
    {'code': '+33', 'country': '🇫🇷 France'},
    {'code': '+55', 'country': '🇧🇷 Brazil'},
  ];

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  void _sendOTP() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();

    final phoneNumber = '$_selectedCountryCode${_phoneController.text.trim()}';

    ref.read(authNotifierProvider.notifier).verifyPhoneNumber(
      phoneNumber: phoneNumber,
      onCodeSent: (verificationId, resendToken) {
        if (mounted) {
          context.push('/auth/otp', extra: {
            'verificationId': verificationId,
            'phoneNumber': phoneNumber,
            'resendToken': resendToken,
          });
        }
      },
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                painter: _PhoneBgPainter(progress: _bgController.value),
                size: Size.infinite,
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.glassBorder.withValues(alpha: 0.3)),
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
                        children: [
                          const SizedBox(height: 24),
                          // Icon with glow
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF00C853), Color(0xFF00E676)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00C853)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 30,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.phone_android_rounded,
                                color: Colors.white, size: 40),
                          )
                              .animate()
                              .scale(duration: 600.ms, curve: Curves.elasticOut)
                              .fadeIn(duration: 400.ms),

                          const SizedBox(height: 24),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF00C853), Color(0xFF00E676)],
                            ).createShader(bounds),
                            child: const Text(
                              'Phone Login',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.15),
                          const SizedBox(height: 8),
                          const Text(
                            "We'll send a 6-digit OTP to verify your number",
                            style: TextStyle(
                                fontSize: 15, color: AppColors.textSecondary),
                          ).animate().fadeIn(delay: 250.ms),

                          const SizedBox(height: 36),

                          // Glass Card with phone input
                          GlassCard(
                            child: Column(
                              children: [
                                // Country Code Selector
                                Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: AppColors.glassBorder),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedCountryCode,
                                      isExpanded: true,
                                      dropdownColor: AppColors.surfaceLight,
                                      style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 16),
                                      items: _countryCodes.map((cc) {
                                        return DropdownMenuItem<String>(
                                          value: cc['code'],
                                          child: Text(
                                              '${cc['country']} (${cc['code']})'),
                                        );
                                      }).toList(),
                                      onChanged: (v) => setState(
                                          () => _selectedCountryCode = v!),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Phone Number Field
                                TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  decoration: InputDecoration(
                                    labelText: 'Mobile Number',
                                    prefixIcon: ShaderMask(
                                      shaderCallback: (bounds) =>
                                          const LinearGradient(
                                        colors: [
                                          Color(0xFF00C853),
                                          Color(0xFF00E676)
                                        ],
                                      ).createShader(bounds),
                                      child: const Icon(Icons.phone_rounded,
                                          color: Colors.white),
                                    ),
                                    prefixText: '$_selectedCountryCode ',
                                    prefixStyle: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600),
                                    counterText: '',
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Please enter your phone number';
                                    }
                                    if (v.length < 10) {
                                      return 'Enter a valid 10-digit number';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.08),

                          const SizedBox(height: 24),

                          // Send OTP Button
                          GestureDetector(
                            onTap: authState.status == AuthStatus.loading
                                ? null
                                : _sendOTP,
                            child: Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: authState.status != AuthStatus.loading
                                    ? const LinearGradient(
                                        colors: [
                                          Color(0xFF00C853),
                                          Color(0xFF00E676)
                                        ],
                                      )
                                    : LinearGradient(
                                        colors: [
                                          const Color(0xFF00C853)
                                              .withValues(alpha: 0.4),
                                          const Color(0xFF00E676)
                                              .withValues(alpha: 0.4),
                                        ],
                                      ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: authState.status !=
                                        AuthStatus.loading
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF00C853)
                                              .withValues(alpha: 0.35),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: authState.status == AuthStatus.loading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.sms_rounded,
                                              color: Colors.white, size: 20),
                                          SizedBox(width: 8),
                                          Text(
                                            'Send OTP',
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.1),

                          const SizedBox(height: 28),

                          // Info card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppColors.glassBorder.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.info.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.info_outline_rounded,
                                      color: AppColors.info, size: 18),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Standard SMS charges may apply. OTP expires in 60 seconds.',
                                    style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: 550.ms),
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

class _PhoneBgPainter extends CustomPainter {
  final double progress;

  _PhoneBgPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final center1 = Offset(
      size.width * (0.75 + sin(progress * 2 * pi) * 0.07),
      size.height * (0.15 + cos(progress * 2 * pi) * 0.04),
    );
    paint.shader = RadialGradient(
      colors: [
        const Color(0xFF00C853).withValues(alpha: 0.12),
        const Color(0xFF00C853).withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center1, radius: size.width * 0.4));
    canvas.drawCircle(center1, size.width * 0.4, paint);

    final center2 = Offset(
      size.width * (0.2 + cos(progress * 2 * pi + 1) * 0.06),
      size.height * (0.75 + sin(progress * 2 * pi + 1) * 0.04),
    );
    paint.shader = RadialGradient(
      colors: [
        AppColors.primary.withValues(alpha: 0.08),
        AppColors.primary.withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center2, radius: size.width * 0.35));
    canvas.drawCircle(center2, size.width * 0.35, paint);

    final random = Random(55);
    for (int i = 0; i < 12; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.3 + random.nextDouble() * 0.7;
      final particleSize = 1.0 + random.nextDouble() * 1.5;
      final y =
          (baseY - (progress * speed * size.height * 0.12)) % size.height;
      final x = baseX + sin(progress * 2 * pi + i) * 8;
      final opacity = 0.05 + random.nextDouble() * 0.1;
      paint.shader = null;
      paint.color = const Color(0xFF00C853)
          .withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PhoneBgPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
