import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../../../services/core_providers.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

/// Modern two-step Forgot Password & Password Reset screen with smooth step
/// transitions, live strength meter, and Firebase/offline recovery validation.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _codeFocus = FocusNode();
  final _newPasswordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  AutovalidateMode _emailAutoValidate = AutovalidateMode.disabled;
  AutovalidateMode _resetAutoValidate = AutovalidateMode.disabled;
  String? _statusMessage;
  bool _codeSent = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _codeFocus.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    setState(() => _emailAutoValidate = AutovalidateMode.onUserInteraction);
    if (!_emailFormKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final msg = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(_emailController.text.trim());
    if (!mounted) return;
    if (msg != null) {
      setState(() {
        _statusMessage = msg;
        _codeSent = true;
      });
    }
  }

  Future<void> _confirmReset() async {
    setState(() => _resetAutoValidate = AutovalidateMode.onUserInteraction);
    if (!_resetFormKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final ok = await ref.read(authControllerProvider.notifier).confirmPasswordReset(
          email: _emailController.text.trim(),
          code: _codeController.text.trim(),
          newPassword: _newPasswordController.text,
        );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password updated. Sign in with your new password.'),
        ),
      );
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final firebase = ref.watch(firebaseServiceProvider);
    final brand = context.assetraColors;

    return AuthScaffold(
      title: 'Recover Access',
      subtitle: 'Verify your email and set a new password',
      showBack: true,
      onBack: () {
        ref.read(authControllerProvider.notifier).clearError();
        context.pop();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.xlBorder,
              side: BorderSide(color: brand.cardBorder),
            ),
            child: Padding(
              padding: AppSpacing.cardPadding + const EdgeInsets.all(2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StepIndicator(
                          stepNumber: '1',
                          label: 'Verify Email',
                          active: !_codeSent,
                          completed: _codeSent,
                        ),
                      ),
                      AppSpacing.hSm,
                      Expanded(
                        child: _StepIndicator(
                          stepNumber: '2',
                          label: 'New Password',
                          active: _codeSent,
                          completed: false,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vLg,
                  AuthFeedbackBanner(message: authState.errorMessage),
                  AuthFeedbackBanner(message: _statusMessage, isError: false),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: !_codeSent
                        ? Form(
                            key: _emailFormKey,
                            autovalidateMode: _emailAutoValidate,
                            child: Column(
                              key: const ValueKey('step-verify-email'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Forgot your password?',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                AppSpacing.vXxs,
                                Text(
                                  firebase.isConfigured
                                      ? 'We will send a password reset link via Firebase Auth.'
                                      : 'Offline mode active: enter your email to generate a local recovery code.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                AppSpacing.vLg,
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _sendReset(),
                                  onChanged: (_) => ref
                                      .read(authControllerProvider.notifier)
                                      .clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Registered Email',
                                    hintText: 'resident@community.org',
                                    prefixIcon: Icon(Icons.mail_outline_rounded),
                                  ),
                                  validator: AuthValidators.validateEmail,
                                ),
                                AppSpacing.vLg,
                                FilledButton.icon(
                                  onPressed: authState.isLoading ? null : _sendReset,
                                  icon: authState.isLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.mark_email_read_outlined,
                                          color: AssetraPalette.goldBright,
                                        ),
                                  label: const Text('Send Recovery Instructions'),
                                ),
                              ],
                            ),
                          )
                        : Form(
                            key: _resetFormKey,
                            autovalidateMode: _resetAutoValidate,
                            child: Column(
                              key: const ValueKey('step-reset-password'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Reset Password',
                                        style: Theme.of(context).textTheme.titleLarge,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => setState(() {
                                        _codeSent = false;
                                        _statusMessage = null;
                                        ref
                                            .read(authControllerProvider.notifier)
                                            .clearError();
                                      }),
                                      child: const Text('Change Email'),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Resetting account: ${_emailController.text.trim()}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                AppSpacing.vMd,
                                TextFormField(
                                  controller: _codeController,
                                  focusNode: _codeFocus,
                                  textInputAction: TextInputAction.next,
                                  onFieldSubmitted: (_) =>
                                      _newPasswordFocus.requestFocus(),
                                  onChanged: (_) => ref
                                      .read(authControllerProvider.notifier)
                                      .clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Reset Code (246810 offline)',
                                    prefixIcon: Icon(Icons.pin_outlined),
                                  ),
                                  validator: AuthValidators.validateResetCode,
                                ),
                                AppSpacing.vMd,
                                TextFormField(
                                  controller: _newPasswordController,
                                  focusNode: _newPasswordFocus,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.next,
                                  onFieldSubmitted: (_) =>
                                      _confirmPasswordFocus.requestFocus(),
                                  onChanged: (_) {
                                    ref
                                        .read(authControllerProvider.notifier)
                                        .clearError();
                                    setState(() {});
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'New Password',
                                    hintText: '6+ characters with letter & number',
                                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                                    suffixIcon: IconButton(
                                      tooltip: _obscurePassword
                                          ? 'Show password'
                                          : 'Hide password',
                                      onPressed: () => setState(
                                        () => _obscurePassword = !_obscurePassword,
                                      ),
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => AuthValidators.validatePassword(
                                    v,
                                    requireComplexity: true,
                                  ),
                                ),
                                PasswordStrengthMeter(
                                  password: _newPasswordController.text,
                                ),
                                AppSpacing.vMd,
                                TextFormField(
                                  controller: _confirmPasswordController,
                                  focusNode: _confirmPasswordFocus,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _confirmReset(),
                                  onChanged: (_) => ref
                                      .read(authControllerProvider.notifier)
                                      .clearError(),
                                  decoration: const InputDecoration(
                                    labelText: 'Confirm New Password',
                                    prefixIcon: Icon(Icons.verified_user_outlined),
                                  ),
                                  validator: (v) =>
                                      AuthValidators.validateConfirmPassword(
                                    v,
                                    _newPasswordController.text,
                                  ),
                                ),
                                AppSpacing.vLg,
                                FilledButton.icon(
                                  onPressed:
                                      authState.isLoading ? null : _confirmReset,
                                  icon: const Icon(
                                    Icons.lock_reset_rounded,
                                    color: AssetraPalette.goldBright,
                                  ),
                                  label: Text(
                                    authState.isLoading
                                        ? 'Updating...'
                                        : 'Confirm New Password',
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
          if (!firebase.isConfigured) ...[
            AppSpacing.vMd,
            Card(
              child: Padding(
                padding: AppSpacing.compactCardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AssetraPalette.gold,
                        ),
                        AppSpacing.hSm,
                        Expanded(
                          child: Text(
                            'Firebase Configuration Status',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vXs,
                    Text(
                      AppConstants.firebaseSetupInstructions,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.stepNumber,
    required this.label,
    required this.active,
    required this.completed,
  });

  final String stepNumber;
  final String label;
  final bool active;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final highlighted = active || completed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? (brand.isDark
                ? AssetraPalette.forestRich
                : AssetraPalette.mint.withValues(alpha: 0.72))
            : brand.subtleSurface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(
          color: highlighted ? brand.accentGreen : brand.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: highlighted ? AssetraPalette.forestPrimary : brand.cardSurface,
            ),
            child: completed
                ? const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: AssetraPalette.goldBright,
                  )
                : Text(
                    stepNumber,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: highlighted
                          ? AssetraPalette.goldBright
                          : brand.mutedText,
                    ),
                  ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
                color: highlighted ? null : brand.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
