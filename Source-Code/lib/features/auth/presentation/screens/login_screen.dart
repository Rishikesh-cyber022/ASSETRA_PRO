import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../services/core_providers.dart';
import '../../../../widgets/animated_entrance.dart';
import '../../../../widgets/assetra_logo.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_provider.dart';

/// Branded Assetra login page displaying the AssetraLogo, role-ready auth,
/// recovery links, and clear Firebase setup status when unconfigured.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authControllerProvider.notifier).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          rememberMe: _rememberMe,
        );
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    }
  }

  Future<void> _continueAsGuest(UserRole role) async {
    await ref.read(authControllerProvider.notifier).signInAsGuest(role: role);
    if (!mounted) return;
    context.go('/home');
  }

  void _showFirebaseSetupDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.local_fire_department_rounded, color: AssetraPalette.gold),
              SizedBox(width: 8),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    final authState = ref.watch(authControllerProvider);
    final firebase = ref.watch(firebaseServiceProvider);

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 235,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AssetraPalette.forestDeep,
                  AssetraPalette.forestPrimary,
                  AssetraPalette.forestRich,
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedEntrance(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AssetraPalette.ivory.withValues(alpha: 0.12),
                                border: Border.all(
                                  color: AssetraPalette.goldBright.withValues(alpha: 0.50),
                                  width: 1.4,
                                ),
                              ),
                              child: const AssetraLogo(
                                size: 68,
                                showGroundRing: true,
                                onDarkBackground: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Welcome to ${AppConstants.appName}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: AssetraPalette.ivory,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              AppConstants.appTagline,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AssetraPalette.mint,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 90),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                            side: BorderSide(
                              color: isDark
                                  ? AssetraPalette.darkBorder
                                  : AssetraPalette.sageBorder,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 8,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AssetraPalette.gold.withValues(alpha: 0.22)
                                              : AssetraPalette.goldSoft,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'SIGN IN',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: 0.8,
                                                color: isDark
                                                    ? AssetraPalette.goldBright
                                                    : AssetraPalette.forestDeep,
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
                                  const SizedBox(height: 8),
                                  Text(
                                    'Access Community Asset Register',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    firebase.statusMessage,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  if (authState.errorMessage != null) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AssetraPalette.dangerCrimson
                                            .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AssetraPalette.dangerCrimson
                                              .withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: Text(
                                        authState.errorMessage!,
                                        style: const TextStyle(
                                          color: AssetraPalette.dangerCrimson,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      labelText: 'Email address',
                                      hintText: 'resident@community.org',
                                      prefixIcon: Icon(Icons.alternate_email_rounded),
                                    ),
                                    validator: (value) {
                                      final text = (value ?? '').trim();
                                      if (text.isEmpty || !text.contains('@')) {
                                        return 'Enter a valid email address';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submitLogin(),
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      hintText: 'Minimum 6 characters',
                                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                                      suffixIcon: IconButton(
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
                                    validator: (value) {
                                      if ((value ?? '').length < 6) {
                                        return 'Password must be at least 6 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 8,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Checkbox(
                                            value: _rememberMe,
                                            activeColor: AssetraPalette.forestPrimary,
                                            onChanged: (v) =>
                                                setState(() => _rememberMe = v ?? true),
                                          ),
                                          GestureDetector(
                                            onTap: () =>
                                                setState(() => _rememberMe = !_rememberMe),
                                            child: Text(
                                              'Remember session',
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                      TextButton(
                                        onPressed: () => context.push('/forgot-password'),
                                        child: const Text('Forgot Password?'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  FilledButton.icon(
                                    onPressed: authState.isLoading ? null : _submitLogin,
                                    icon: authState.isLoading
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.login_rounded,
                                            color: AssetraPalette.goldBright,
                                          ),
                                    label: Text(
                                      authState.isLoading
                                          ? 'Signing in...'
                                          : 'Sign In to Assetra',
                                    ),
                                  ),
                                  const SizedBox(height: 10),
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
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'New to Assetra?',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      TextButton(
                                        onPressed: () => context.push('/register'),
                                        child: const Text('Create Account'),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 18),
                                  Text(
                                    'Quick Role Preview (Offline/Demo)',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: UserRole.values.map((role) {
                                      return ActionChip(
                                        avatar: Icon(
                                          switch (role) {
                                            UserRole.resident => Icons.person_outline_rounded,
                                            UserRole.volunteer => Icons.volunteer_activism_rounded,
                                            UserRole.admin => Icons.admin_panel_settings_rounded,
                                          },
                                          size: 16,
                                          color: AssetraPalette.forestPrimary,
                                        ),
                                        label: Text(role.label),
                                        onPressed: authState.isLoading
                                            ? null
                                            : () => _continueAsGuest(role),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
