import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/assetra_logo.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Animated Assetra brand splash screen matching the native launch theme and
/// showcasing the sculpted Assetra monogram, location pin, and leaf emblem.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 1650),
  });

  final Duration duration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutBack),
    );
    _fadeAnim = CurvedAnimation(parent: _introController, curve: Curves.easeOut);
    _introController.forward();

    _timer = Timer(widget.duration, _proceed);
  }

  void _proceed() {
    if (!mounted || _navigated) return;
    _navigated = true;
    _timer?.cancel();
    _pulseController.stop();
    final auth = ref.read(authControllerProvider);
    if (auth.isAuthenticated) {
      context.go('/home');
    } else if (!auth.onboardingCompleted) {
      context.go('/onboarding');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _proceed,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: AssetraGradients.hero),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final glowScale = 1.0 + (_pulseController.value * 0.08);
                  return Transform.scale(
                    scale: glowScale,
                    child: Container(
                      width: 264,
                      height: 264,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AssetraPalette.gold.withValues(alpha: 0.24),
                            AssetraPalette.mint.withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl + 4,
                    vertical: AppSpacing.xxxl,
                  ),
                  child: Column(
                    children: [
                      const Spacer(),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: ScaleTransition(
                          scale: _scaleAnim,
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AssetraPalette.forestDeep.withValues(alpha: 0.46),
                              border: Border.all(
                                color: AssetraPalette.goldBright.withValues(alpha: 0.48),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.30),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: const AssetraLogo(
                              size: 118,
                              showGroundRing: true,
                              onDarkBackground: true,
                            ),
                          ),
                        ),
                      ),
                      AppSpacing.vXxl,
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: Column(
                          children: [
                            Text(
                              'ASSETRA',
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                    color: AssetraPalette.ivory,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 4.5,
                                  ),
                            ),
                            AppSpacing.vSm,
                            Container(
                              width: 56,
                              height: 3,
                              decoration: BoxDecoration(
                                borderRadius: AppRadius.pillBorder,
                                gradient: const LinearGradient(
                                  colors: [
                                    AssetraPalette.gold,
                                    AssetraPalette.goldBright,
                                  ],
                                ),
                              ),
                            ),
                            AppSpacing.vMd,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: AssetraPalette.gold.withValues(alpha: 0.16),
                                borderRadius: AppRadius.pillBorder,
                                border: Border.all(
                                  color: AssetraPalette.goldBright.withValues(alpha: 0.38),
                                ),
                              ),
                              child: const Text(
                                'COMMUNITY ASSET REGISTER',
                                style: TextStyle(
                                  color: AssetraPalette.goldBright,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            AppSpacing.vSm,
                            Text(
                              AppConstants.appTagline,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: AssetraPalette.mint,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: Column(
                          children: [
                            SizedBox(
                              width: 152,
                              child: ClipRRect(
                                borderRadius: AppRadius.pillBorder,
                                child: LinearProgressIndicator(
                                  minHeight: 4,
                                  backgroundColor:
                                      AssetraPalette.sage.withValues(alpha: 0.25),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    AssetraPalette.goldBright,
                                  ),
                                ),
                              ),
                            ),
                            AppSpacing.vMd,
                            Text(
                              'Tap anywhere to continue',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AssetraPalette.sageMuted,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
