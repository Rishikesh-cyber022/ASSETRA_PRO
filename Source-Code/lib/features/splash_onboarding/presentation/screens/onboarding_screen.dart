import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../../widgets/assetra_logo.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Multi-slide onboarding introducing Assetra's Community Asset Register modules.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  bool _finishing = false;

  static const _slides = [
    _OnboardingSlide(
      icon: Icons.inventory_2_rounded,
      tag: 'COMMUNITY REGISTER',
      title: 'Catalog Every Shared Local Asset',
      description:
          'Document public halls, rainwater tanks, solar stations, parks, and shared tools with photos, condition grades, and availability.',
    ),
    _OnboardingSlide(
      icon: Icons.map_rounded,
      tag: 'GEOSPATIAL DISCOVERY',
      title: 'Explore Assets on an Interactive Map',
      description:
          'Pinpoint resources across neighborhoods, filter by category or availability, and jump directly to asset details.',
    ),
    _OnboardingSlide(
      icon: Icons.volunteer_activism_rounded,
      tag: 'NEEDS & VOLUNTEERS',
      title: 'Coordinate Requests, Drives & Volunteers',
      description:
          'Submit community needs with priority levels, connect local volunteers by skill, and track community events in one place.',
    ),
    _OnboardingSlide(
      icon: Icons.cloud_sync_rounded,
      tag: 'OFFLINE-FIRST SYNC',
      title: 'Reliable Anywhere, Online or Offline',
      description:
          'Work seamlessly in low-connectivity zones. Changes cache locally and queue safely until connectivity returns.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    if (_finishing) return;
    _finishing = true;
    await ref.read(authControllerProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            children: [
              Row(
                children: [
                  const AssetraLogoLockup(
                    logoSize: 36,
                    subtitle: 'Community Asset Register',
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: const Text('Skip'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return AnimatedEntrance(
                      key: ValueKey('slide-$index'),
                      offsetY: 0,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                            Container(
                              width: 170,
                              height: 170,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: isDark
                                      ? [
                                          AssetraPalette.forestRich,
                                          AssetraPalette.darkCard,
                                        ]
                                      : [
                                          AssetraPalette.mint,
                                          AssetraPalette.ivory,
                                        ],
                                ),
                                border: Border.all(
                                  color: AssetraPalette.gold.withValues(alpha: 0.45),
                                  width: 2,
                                ),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(
                                    slide.icon,
                                    size: 68,
                                    color: isDark
                                        ? AssetraPalette.goldBright
                                        : AssetraPalette.forestPrimary,
                                  ),
                                  const Positioned(
                                    bottom: 16,
                                    right: 16,
                                    child: AssetraLogo(size: 40),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AssetraPalette.gold.withValues(alpha: 0.22)
                                    : AssetraPalette.goldSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                slide.tag,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.9,
                                      color: isDark
                                          ? AssetraPalette.goldBright
                                          : AssetraPalette.forestDeep,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                              ),
                            ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: active
                          ? (isDark
                              ? AssetraPalette.goldBright
                              : AssetraPalette.forestPrimary)
                          : colors.outlineVariant,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                        ),
                        child: const Text('Back'),
                      ),
                    )
                  else
                    const Spacer(),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: isLast
                          ? _finishOnboarding
                          : () => _pageController.nextPage(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutCubic,
                              ),
                      icon: Icon(
                        isLast ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded,
                        color: AssetraPalette.goldBright,
                      ),
                      label: Text(isLast ? 'Get Started' : 'Continue'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.tag,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String tag;
  final String title;
  final String description;
}
