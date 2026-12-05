import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Shown twice: first by BootApp while Supabase starts (AuthController does not exist yet),
/// then as the first route. AuthController navigates away by itself when restore() finishes.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;
    return Scaffold(
      backgroundColor: const Color(0xFF0D1612),
      body: SafeArea(
        child: auth == null
            ? const _SplashCanvas(busy: true)
            : Obx(() {
                final failed =
                    !auth.isRestoring.value &&
                    auth.errorMessage.value.isNotEmpty;
                return _SplashCanvas(
                  busy: !failed,
                  message: failed ? auth.errorMessage.value : null,
                  onRetry: failed ? auth.restore : null,
                );
              }),
      ),
    );
  }
}

class _SplashCanvas extends StatefulWidget {
  const _SplashCanvas({
    required this.busy,
    this.message,
    this.onRetry,
  });

  final bool busy;
  final String? message;
  final VoidCallback? onRetry;

  @override
  State<_SplashCanvas> createState() => _SplashCanvasState();
}

class _SplashCanvasState extends State<_SplashCanvas>
    with SingleTickerProviderStateMixin {
  static const _bgColor = Color(0xFF0D1612);
  static const _cardColor = Color(0xFF14201A);
  static const _cardBorder = Color(0xFF24382E);
  static const _accentGreen = Color(0xFF238B57);
  static const _accentGold = Color(0xFFD9A536);
  static const _mintText = Color(0xFF7EC89E);
  static const _mutedText = Color(0xFF9AA6A0);

  late final AnimationController _pulseCtrl;
  late final Animation<double> _glowScale;
  late final Animation<double> _glowOpacity;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _glowScale = Tween<double>(begin: 0.94, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _glowOpacity = Tween<double>(begin: 0.22, end: 0.48).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Ambient radial emerald & gold lighting
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.22),
                radius: 0.95,
                colors: [
                  _accentGreen.withValues(alpha: 0.18),
                  _accentGold.withValues(alpha: 0.05),
                  _bgColor,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),

        // Main centered content
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Pulsing Emblem Medallion
                  SizedBox(
                    width: 176,
                    height: 176,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Animated outer aura ring
                        AnimatedBuilder(
                          animation: _pulseCtrl,
                          builder: (context, _) {
                            return Transform.scale(
                              scale: _glowScale.value,
                              child: Container(
                                width: 162,
                                height: 162,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      _accentGreen.withValues(
                                        alpha: _glowOpacity.value,
                                      ),
                                      _accentGold.withValues(
                                        alpha: _glowOpacity.value * 0.65,
                                      ),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // Emerald & Gold gradient rim framing the black JPG seamlessly
                        Container(
                          width: 136,
                          height: 136,
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(32),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                _accentGreen,
                                _accentGold,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _accentGreen.withValues(alpha: 0.28),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                              BoxShadow(
                                color: _accentGold.withValues(alpha: 0.14),
                                blurRadius: 32,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(29.5),
                            ),
                            child: Image.asset(
                              'assets/images/uin_logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.apartment_rounded,
                                size: 64,
                                color: _mintText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // University Institutional Pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _cardBorder),
                    ),
                    child: const Text(
                      'UIN MAULANA MALIK IBRAHIM MALANG',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _accentGold,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Brand Title: Campus (white) + Care (emerald)
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                      children: [
                        TextSpan(
                          text: 'Campus',
                          style: TextStyle(color: Colors.white),
                        ),
                        TextSpan(
                          text: 'Care',
                          style: TextStyle(color: _accentGreen),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Report It. Track It. Improve Your Campus',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _mutedText,
                      fontSize: 13,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Loading vs. Offline Retry State
                  if (widget.busy) ...[
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.8,
                        color: _mintText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Preparing your campus workspace...',
                      style: TextStyle(
                        color: _mutedText,
                        fontSize: 12.5,
                      ),
                    ),
                  ],

                  if (widget.message != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF5A2B2B)),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            color: Color(0xFFFF8A8A),
                            size: 28,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.message!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFFFB4B4),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: widget.onRetry,
                            style: FilledButton.styleFrom(
                              backgroundColor: _accentGreen,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(156, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text(
                              'Try again',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}