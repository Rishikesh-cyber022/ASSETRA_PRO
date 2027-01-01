import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../../../services/core_providers.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

/// Branded Assetra login page featuring the AssetraLogo, animated validation
/// feedback, Firebase setup status, and role-ready offline/demo access.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  AutovalidateMode _autoValidate = AutovalidateMode.disabled;
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    setState(() => _autoValidate = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final ok = await ref.read(authControllerProvider.notifier).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          rememberMe: _rememberMe,
        );
    if (!mounted) return;
    if (ok) {
      TextInput.finishAutofillContext();
      context.go('/home');
    }
  }

  Future<void> _continueAsGuest(UserRole role) async {
    await ref.read(authControllerProvider.notifier).signInAsGuest(role: role);
    if (!mounted) return;
    context.go('/home');
  }

  void _openAuthRoute(String path) {
    ref.read(authControllerProvider.notifier).clearError();
    context.push(path);
  }

  void _showFirebaseSetupDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
          title: const Row(
            children: [
              Icon(Icons.local_fire_department_rounded, color: AssetraPalette.gold),
              AppSpacing.hSm,
              Expanded(child: Text('Firebase Setup Guide')),
            ],
          ),
          content: const SingleChildScrollView(
            child: Text(AppConstants.firebaseSetupInstructions),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.assetraColors;
    final authState = ref.watch(authControllerProvider);
    final firebase = ref.watch(firebaseServiceProvider);

    return AuthScaffold(
      title: 'Welcome to ${AppConstants.appName}',
      subtitle: AppConstants.appTagline,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xlBorder,
          side: BorderSide(color: brand.cardBorder),
        ),
        child: Padding(
          padding: AppSpacing.cardPadding + const EdgeInsets.all(2),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              autovalidateMode: _autoValidate,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: brand.goldContainer,
                        borderRadius: AppRadius.pillBorder,
                      ),
                      child: Text(
                        'SIGN IN',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: brand.onGoldContainer,
                            ),
                      ),
                    ),
                    if (!firebase.isConfigured)
                      TextButton.icon(
                        onPressed: _showFirebaseSetupDialog,
                        icon: const Icon(Icons.info_outline_rounded, size: 16),
                        label: const Text('Firebase Setup'),
                      ),
                  ],
                ),
                AppSpacing.vSm,
                Text(
                  'Access Community Asset Register',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                AppSpacing.vXxs,
                Text(
                  firebase.statusMessage,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                AppSpacing.vMd,
                AuthFeedbackBanner(message: authState.errorMessage),
                TextFormField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                  onChanged: (_) =>
                      ref.read(authControllerProvider.notifier).clearError(),
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    hintText: 'resident@community.org',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: AuthValidators.validateEmail,
                ),
                AppSpacing.vMd,
                TextFormField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  obscureText: _obscurePassword,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submitLogin(),
                  onChanged: (_) =>
                      ref.read(authControllerProvider.notifier).clearError(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Minimum 6 characters',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          key: ValueKey(_obscurePassword),
                        ),
                      ),
                    ),
                  ),
                  validator: (v) => AuthValidators.validatePassword(v),
                ),
                AppSpacing.vSm,
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          activeColor: AssetraPalette.forestPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          onChanged: (v) =>
                              setState(() => _rememberMe = v ?? true),
                        ),
                        InkWell(
                          borderRadius: AppRadius.smBorder,
                          onTap: () => setState(() => _rememberMe = !_rememberMe),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            child: Text(
                              'Remember session',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => _openAuthRoute('/forgot-password'),
                      child: const Text('Forgot Password?'),
                    ),
                  ],
                ),
                AppSpacing.vSm,
                FilledButton.icon(
                  onPressed: authState.isLoading ? null : _submitLogin,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: authState.isLoading
                        ? const SizedBox(
                            key: ValueKey('login-spinner'),
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.login_rounded,
                            key: ValueKey('login-icon'),
                            color: AssetraPalette.goldBright,
                          ),
                  ),
                  label: Text(
                    authState.isLoading ? 'Signing in...' : 'Sign In to Assetra',
                  ),
                ),
                AppSpacing.vSm,
                OutlinedButton.icon(
                  onPressed: authState.isLoading
                      ? null
                      : () => _continueAsGuest(UserRole.resident),
                  icon: const Icon(
                    Icons.explore_rounded,
                    color: AssetraPalette.sage,
                  ),
                  label: const Text('Continue as Guest'),
                ),
                AppSpacing.vMd,
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'New to Assetra?',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: () => _openAuthRoute('/register'),
                      child: const Text('Create Account'),
                    ),
                  ],
                ),
                const Divider(),
                Text(
                  'Quick Role Preview (Offline/Demo)',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: brand.mutedText,
                      ),
                ),
                AppSpacing.vSm,
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: UserRole.values.map((role) {
                    return ActionChip(
                      avatar: Icon(
                        switch (role) {
                          UserRole.resident => Icons.person_outline_rounded,
                          UserRole.volunteer => Icons.volunteer_activism_rounded,
                          UserRole.admin => Icons.admin_panel_settings_rounded,
                        },
                        size: 16,
                        color: brand.accentGreen,
                      ),
                      label: Text(role.label),
                      onPressed:
                          authState.isLoading ? null : () => _continueAsGuest(role),
                    );
                  }).toList(),
                ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }
}
