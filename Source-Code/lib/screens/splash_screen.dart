import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';
import '../widgets/assetra_logo.dart';

/// Animated brand splash screen introducing Assetra before login/main shell.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 1650),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    final curved = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOutBack,
    );
    _scaleAnim = Tween<double>(begin: 0.72, end: 1.0).animate(curved);
    _fadeAnim = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOut,
    );

    _introController.forward();
    _timer = Timer(widget.duration, _finish);
  }

  void _finish() {
    if (!mounted || _completed) return;
    _completed = true;
    widget.onFinished();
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
        onTap: _finish,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AssetraPalette.forestDeep,
                AssetraPalette.forestPrimary,
                Color(0xFF214E3A),
              ],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Subtle botanical radial glow behind emblem.
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final glowScale = 1.0 + (_pulseController.value * 0.08);
                  return Transform.scale(
                    scale: glowScale,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AssetraPalette.gold.withValues(alpha: 0.20),
                            AssetraPalette.sage.withValues(alpha: 0.08),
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
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: ScaleTransition(
                          scale: _scaleAnim,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AssetraPalette.forestDeep.withValues(alpha: 0.48),
                              border: Border.all(
                                color: AssetraPalette.gold.withValues(alpha: 0.42),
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
                              size: 112,
                              showGroundRing: true,
                              onDarkBackground: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      FadeTransition(
                        opacity: _fadeAnim,
                        child: Column(
                          children: [
                            Text(
                              'ASSETRA',
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                    color: AssetraPalette.ivory,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 4.0,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: 54,
                              height: 3,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  colors: [
                                    AssetraPalette.gold,
                                    AssetraPalette.goldBright,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              AppConstants.appTagline,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: AssetraPalette.sageMist,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.4,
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
                              width: 148,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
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
                            const SizedBox(height: 14),
                            Text(
                              'Tap anywhere to continue',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AssetraPalette.sageMuted,
                                    letterSpacing: 0.3,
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
