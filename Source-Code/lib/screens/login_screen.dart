import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/assetra_logo.dart';

/// Branded Assetra login screen using the Forest Green, Sage, Ivory, and Gold palette.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onAuthenticated,
    this.initialEmail = '',
  });

  final Future<void> Function({
    required String email,
    required bool rememberMe,
    required bool isGuest,
  }) onAuthenticated;

  final String initialEmail;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitCredentials() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await widget.onAuthenticated(
        email: _emailController.text.trim(),
        rememberMe: _rememberMe,
        isGuest: false,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _continueAsGuest() async {
    setState(() => _submitting = true);
    try {
      await widget.onAuthenticated(
        email: 'guest@assetra.app',
        rememberMe: _rememberMe,
        isGuest: true,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showResetNotice() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.lock_reset_rounded, color: AssetraPalette.gold),
              SizedBox(width: 10),
              Text('Account Access'),
            ],
          ),
          content: const Text(
            'Assetra is currently running in offline-first local mode without a cloud auth project connected. Enter any valid email and 6+ character password, or tap "Continue as Guest" to explore all features.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got it'),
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

    return Scaffold(
      body: Stack(
        children: [
          // Top atmospheric forest & sage backdrop header curve.
          Container(
            height: 240,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AssetraPalette.forestDeep,
                  AssetraPalette.forestPrimary,
                  AssetraPalette.forestMid,
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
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
                                color: AssetraPalette.ivoryCard.withValues(alpha: 0.12),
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
                                    letterSpacing: -0.3,
                                  ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              AppConstants.appTagline,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AssetraPalette.sageMist,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 110),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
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
                                  Row(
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
                                          'MEMBER PORTAL',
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
                                      const Spacer(),
                                      const Icon(
                                        Icons.eco_rounded,
                                        size: 20,
                                        color: AssetraPalette.sage,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Sign in to your workspace',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Access site calculators, saved assessments, and water conservation guides.',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      labelText: 'Email address',
                                      hintText: 'you@assetra.app',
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
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submitCredentials(),
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      hintText: 'Minimum 6 characters',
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
                                    validator: (value) {
                                      if ((value ?? '').length < 6) {
                                        return 'Password must be at least 6 characters';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Checkbox(
                                        value: _rememberMe,
                                        activeColor: AssetraPalette.forestPrimary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        onChanged: (value) =>
                                            setState(() => _rememberMe = value ?? true),
                                      ),
                                      GestureDetector(
                                        onTap: () => setState(
                                          () => _rememberMe = !_rememberMe,
                                        ),
                                        child: Text(
                                          'Keep me signed in',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ),
                                      const Spacer(),
                                      TextButton(
                                        onPressed: _showResetNotice,
                                        child: const Text('Help?'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton.icon(
                                    onPressed: _submitting ? null : _submitCredentials,
                                    icon: _submitting
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: AssetraPalette.goldBright,
                                          ),
                                    label: Text(
                                      _submitting ? 'Signing in...' : 'Sign In to Assetra',
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    onPressed: _submitting ? null : _continueAsGuest,
                                    icon: const Icon(
                                      Icons.explore_outlined,
                                      color: AssetraPalette.sage,
                                    ),
                                    label: const Text('Continue as Guest'),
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
