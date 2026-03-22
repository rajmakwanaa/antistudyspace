import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String verificationId;
  final String phoneNumber;
  final int? resendToken;

  const OtpScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    this.resendToken,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen>
    with TickerProviderStateMixin {
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late String _verificationId;
  int? _resendToken;
  int _resendCountdown = 60;
  Timer? _timer;
  bool _canResend = false;
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _resendToken = widget.resendToken;
    _startResendTimer();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    _timer?.cancel();
    _bgController.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _resendCountdown = 60;
    _canResend = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        setState(() => _canResend = true);
        timer.cancel();
      }
    });
  }

  String get _otpCode => _otpControllers.map((c) => c.text).join();

  void _verifyOTP() {
    final code = _otpCode;
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter the full 6-digit OTP'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();

    ref.read(authNotifierProvider.notifier).signInWithOTP(
      verificationId: _verificationId,
      smsCode: code,
    );
  }

  void _resendOTP() {
    if (!_canResend) return;
    HapticFeedback.lightImpact();

    ref.read(authNotifierProvider.notifier).verifyPhoneNumber(
      phoneNumber: widget.phoneNumber,
      forceResendingToken: _resendToken,
      onCodeSent: (verificationId, resendToken) {
        if (mounted) {
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
          });
          _startResendTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('OTP resent successfully!'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
    );
  }

  void _onOtpChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    if (_otpCode.length == 6) {
      _verifyOTP();
    }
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
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
        ref.read(authNotifierProvider.notifier).resetState();
      }
    });

    final maskedPhone = widget.phoneNumber.length > 4
        ? '${'*' * (widget.phoneNumber.length - 4)}${widget.phoneNumber.substring(widget.phoneNumber.length - 4)}'
        : widget.phoneNumber;

    return PopScope(
      canPop: authState.status != AuthStatus.loading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && authState.status == AuthStatus.loading) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please wait while verification is in progress...'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // Animated background
            AnimatedBuilder(
              animation: _bgController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _OtpBgPainter(progress: _bgController.value),
                  size: Size.infinite,
                );
              },
            ),

            SafeArea(
              child: Column(
                children: [
                  // Back button
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 24),
                          // Lock Icon with glow
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF7C4DFF),
                                  Color(0xFFB388FF)
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7C4DFF)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 30,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.lock_open_rounded,
                                color: Colors.white, size: 40),
                          )
                              .animate()
                              .scale(
                                  duration: 600.ms,
                                  curve: Curves.elasticOut)
                              .fadeIn(duration: 400.ms),

                          const SizedBox(height: 24),
                          ShaderMask(
                            shaderCallback: (bounds) =>
                                const LinearGradient(
                              colors: [
                                Color(0xFF7C4DFF),
                                Color(0xFFB388FF)
                              ],
                            ).createShader(bounds),
                            child: const Text(
                              'Verify OTP',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ).animate().fadeIn(delay: 100.ms),
                          const SizedBox(height: 8),
                          Text(
                            'Enter the 6-digit code sent to\n$maskedPhone',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                                height: 1.4),
                          ).animate().fadeIn(delay: 200.ms),

                          const SizedBox(height: 40),

                          // OTP Fields with neon glow
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(6, (index) {
                              final hasFocus =
                                  _focusNodes[index].hasFocus;
                              final hasValue =
                                  _otpControllers[index].text.isNotEmpty;
                              return Container(
                                width: 48,
                                height: 60,
                                margin: EdgeInsets.only(
                                  left: index == 0 ? 0 : 5,
                                  right: index == 5 ? 0 : 5,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: (hasFocus || hasValue)
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF7C4DFF)
                                                .withValues(alpha: 0.4),
                                            blurRadius: 12,
                                            spreadRadius: 0,
                                          ),
                                        ]
                                      : [],
                                ),
                                child: TextFormField(
                                  controller: _otpControllers[index],
                                  focusNode: _focusNodes[index],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  maxLength: 1,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    counterText: '',
                                    filled: true,
                                    fillColor: AppColors.surfaceLight,
                                    border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                          color: hasValue
                                              ? const Color(0xFF7C4DFF)
                                              : AppColors.glassBorder),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                          color: hasValue
                                              ? const Color(0xFF7C4DFF)
                                                  .withValues(alpha: 0.6)
                                              : AppColors.glassBorder,
                                          width: hasValue ? 1.5 : 1),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(14),
                                      borderSide: const BorderSide(
                                          color: Color(0xFF7C4DFF),
                                          width: 2),
                                    ),
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                            vertical: 16),
                                  ),
                                  onChanged: (v) =>
                                      _onOtpChanged(index, v),
                                ),
                              )
                                  .animate()
                                  .fadeIn(
                                      delay: (300 + index * 60).ms)
                                  .slideY(begin: 0.2);
                            }),
                          ),

                          const SizedBox(height: 32),

                          // Verify Button
                          GestureDetector(
                            onTap: authState.status ==
                                    AuthStatus.loading
                                ? null
                                : _verifyOTP,
                            child: Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: authState.status !=
                                        AuthStatus.loading
                                    ? const LinearGradient(
                                        colors: [
                                          Color(0xFF7C4DFF),
                                          Color(0xFFB388FF)
                                        ],
                                      )
                                    : LinearGradient(
                                        colors: [
                                          const Color(0xFF7C4DFF)
                                              .withValues(alpha: 0.4),
                                          const Color(0xFFB388FF)
                                              .withValues(alpha: 0.4),
                                        ],
                                      ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: authState.status !=
                                        AuthStatus.loading
                                    ? [
                                        BoxShadow(
                                          color:
                                              const Color(0xFF7C4DFF)
                                                  .withValues(
                                                      alpha: 0.35),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Center(
                                child: authState.status ==
                                        AuthStatus.loading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child:
                                            CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                color: Colors.white),
                                      )
                                    : const Text(
                                        'Verify & Sign In',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          )
                              .animate()
                              .fadeIn(delay: 600.ms)
                              .slideY(begin: 0.1),

                          const SizedBox(height: 28),

                          // Resend timer with animated countdown
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Didn't receive the code? ",
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14),
                              ),
                              GestureDetector(
                                onTap:
                                    _canResend ? _resendOTP : null,
                                child: _canResend
                                    ? ShaderMask(
                                        shaderCallback: (bounds) =>
                                            const LinearGradient(
                                          colors: [
                                            Color(0xFF7C4DFF),
                                            Color(0xFFB388FF)
                                          ],
                                        ).createShader(bounds),
                                        child: const Text(
                                          'Resend OTP',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceLight,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '${_resendCountdown}s',
                                          style: const TextStyle(
                                            color:
                                                AppColors.textTertiary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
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
    );
  }
}

class _OtpBgPainter extends CustomPainter {
  final double progress;

  _OtpBgPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final center1 = Offset(
      size.width * (0.8 + sin(progress * 2 * pi) * 0.07),
      size.height * (0.2 + cos(progress * 2 * pi) * 0.05),
    );
    paint.shader = RadialGradient(
      colors: [
        const Color(0xFF7C4DFF).withValues(alpha: 0.15),
        const Color(0xFF7C4DFF).withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center1, radius: size.width * 0.4));
    canvas.drawCircle(center1, size.width * 0.4, paint);

    final center2 = Offset(
      size.width * (0.15 + cos(progress * 2 * pi + 1) * 0.06),
      size.height * (0.7 + sin(progress * 2 * pi + 1) * 0.04),
    );
    paint.shader = RadialGradient(
      colors: [
        const Color(0xFFB388FF).withValues(alpha: 0.1),
        const Color(0xFFB388FF).withValues(alpha: 0.0),
      ],
    ).createShader(
        Rect.fromCircle(center: center2, radius: size.width * 0.35));
    canvas.drawCircle(center2, size.width * 0.35, paint);

    final random = Random(33);
    for (int i = 0; i < 15; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.3 + random.nextDouble() * 0.7;
      final particleSize = 1.0 + random.nextDouble() * 2.0;
      final y =
          (baseY - (progress * speed * size.height * 0.12)) % size.height;
      final x = baseX + sin(progress * 2 * pi + i) * 8;
      final opacity = 0.05 + random.nextDouble() * 0.12;
      paint.shader = null;
      paint.color = const Color(0xFF7C4DFF)
          .withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OtpBgPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
