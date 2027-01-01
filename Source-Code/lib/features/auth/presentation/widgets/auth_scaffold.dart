import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../../widgets/assetra_logo.dart';

/// Shared modern auth layout pairing an arched Forest Green hero header,
/// centered AssetraLogo, subtle ambient gold glow, and scrollable form card.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBack = false,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 245,
            decoration: const BoxDecoration(
              gradient: AssetraGradients.hero,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.headerBottom),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -36,
                  right: -28,
                  child: Container(
                    width: 148,
                    height: 148,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AssetraPalette.gold.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: -24,
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AssetraPalette.mint.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showBack)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton.filledTonal(
                            tooltip: 'Back',
                            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                            style: IconButton.styleFrom(
                              backgroundColor: AssetraPalette.ivory.withValues(alpha: 0.14),
                              foregroundColor: AssetraPalette.ivory,
                            ),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                        ),
                      AnimatedEntrance(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AssetraPalette.ivory.withValues(alpha: 0.12),
                                border: Border.all(
                                  color: AssetraPalette.goldBright.withValues(alpha: 0.52),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const AssetraLogo(
                                size: 68,
                                showGroundRing: true,
                                onDarkBackground: true,
                              ),
                            ),
                            AppSpacing.vSm,
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: AssetraPalette.ivory,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            AppSpacing.vXxs,
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AssetraPalette.mint,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.vLg,
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 90),
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated inline alert banner for auth validation errors or success notices.
class AuthFeedbackBanner extends StatelessWidget {
  const AuthFeedbackBanner({
    super.key,
    required this.message,
    this.isError = true,
  });

  final String? message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: message == null
            ? const SizedBox.shrink()
            : Padding(
                key: ValueKey('${isError}_$message'),
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isError
                        ? AssetraPalette.dangerCrimson.withValues(alpha: 0.10)
                        : (brand.isDark
                            ? AssetraPalette.darkSurface
                            : AssetraPalette.mint.withValues(alpha: 0.72)),
                    borderRadius: AppRadius.mdBorder,
                    border: Border.all(
                      color: isError
                          ? AssetraPalette.dangerCrimson.withValues(alpha: 0.35)
                          : brand.accentGreen.withValues(alpha: 0.38),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        isError
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 18,
                        color: isError
                            ? AssetraPalette.dangerCrimson
                            : brand.accentGreen,
                      ),
                      AppSpacing.hSm,
                      Expanded(
                        child: Text(
                          message!,
                          style: TextStyle(
                            color: isError
                                ? AssetraPalette.dangerCrimson
                                : (brand.isDark
                                    ? AssetraPalette.ivory
                                    : AssetraPalette.forestDeep),
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// Live animated password strength bar + rule checklist chips.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final strength = AuthValidators.evaluatePassword(password);

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: password.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSpacing.vSm,
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: AppRadius.pillBorder,
                        child: LinearProgressIndicator(
                          minHeight: 6,
                          value: strength.fraction,
                          backgroundColor: brand.subtleSurface,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(strength.color),
                        ),
                      ),
                    ),
                    AppSpacing.hSm,
                    Text(
                      strength.label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: strength.color,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vSm,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _RulePill(label: '6+ chars', met: strength.hasMinLength),
                    _RulePill(label: 'Letter', met: strength.hasLetter),
                    _RulePill(label: 'Number', met: strength.hasDigit),
                    _RulePill(
                      label: 'Bonus strength',
                      met: strength.hasSymbolOrUpper,
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _RulePill extends StatelessWidget {
  const _RulePill({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: met
            ? (brand.isDark ? AssetraPalette.forestRich : AssetraPalette.mint)
            : brand.subtleSurface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(
          color: met ? brand.accentGreen.withValues(alpha: 0.45) : brand.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 12,
            color: met ? brand.accentGreen : brand.mutedText,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: met ? FontWeight.w700 : FontWeight.w500,
              color: met ? brand.accentGreen : brand.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
