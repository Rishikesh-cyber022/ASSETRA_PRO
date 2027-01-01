import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../domain/entities/app_user.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';

/// Account registration page with animated role selection cards, live password
/// strength feedback, and strict form validation.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _neighborhoodFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  AutovalidateMode _autoValidate = AutovalidateMode.disabled;
  UserRole _selectedRole = UserRole.resident;
  bool _obscure = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _neighborhoodController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _neighborhoodFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _autoValidate = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final ok = await ref.read(authControllerProvider.notifier).register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          role: _selectedRole,
          neighborhood: _neighborhoodController.text.trim(),
        );
    if (!mounted) return;
    if (ok) {
      TextInput.finishAutofillContext();
      context.go('/home');
    }
  }

  IconData _roleIcon(UserRole role) {
    return switch (role) {
      UserRole.resident => Icons.person_outline_rounded,
      UserRole.volunteer => Icons.volunteer_activism_rounded,
      UserRole.admin => Icons.admin_panel_settings_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final brand = context.assetraColors;

    return AuthScaffold(
      title: 'Join Assetra',
      subtitle: 'Create your Community Asset Register account',
      showBack: true,
      onBack: () {
        ref.read(authControllerProvider.notifier).clearError();
        context.pop();
      },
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
                Row(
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
                        'CREATE ACCOUNT',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: brand.onGoldContainer,
                            ),
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.eco_rounded, size: 18, color: brand.accentGreen),
                  ],
                ),
                AppSpacing.vMd,
                AuthFeedbackBanner(message: authState.errorMessage),
                TextFormField(
                  controller: _nameController,
                  focusNode: _nameFocus,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                  onChanged: (_) =>
                      ref.read(authControllerProvider.notifier).clearError(),
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'e.g., Asha Verma',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: AuthValidators.validateName,
                ),
                AppSpacing.vMd,
                TextFormField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  onFieldSubmitted: (_) => _neighborhoodFocus.requestFocus(),
                  onChanged: (_) =>
                      ref.read(authControllerProvider.notifier).clearError(),
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'asha@community.org',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: AuthValidators.validateEmail,
                ),
                AppSpacing.vMd,
                TextFormField(
                  controller: _neighborhoodController,
                  focusNode: _neighborhoodFocus,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                  decoration: const InputDecoration(
                    labelText: 'Neighborhood / Ward (Optional)',
                    hintText: 'e.g., Ward 4 · North Park',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                AppSpacing.vLg,
                Text(
                  'Select Community Role',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                AppSpacing.vSm,
                Column(
                  children: UserRole.values.map((role) {
                    final selected = _selectedRole == role;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: InkWell(
                        onTap: () => setState(() => _selectedRole = role),
                        borderRadius: AppRadius.mdBorder,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: selected
                                ? (brand.isDark
                                    ? AssetraPalette.forestRich
                                    : AssetraPalette.mint.withValues(alpha: 0.65))
                                : brand.subtleSurface,
                            borderRadius: AppRadius.mdBorder,
                            border: Border.all(
                              color: selected ? brand.accentGreen : brand.cardBorder,
                              width: selected ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AssetraPalette.forestPrimary
                                      : brand.cardSurface,
                                  borderRadius: AppRadius.smBorder,
                                ),
                                child: Icon(
                                  _roleIcon(role),
                                  size: 18,
                                  color: selected
                                      ? AssetraPalette.goldBright
                                      : brand.accentGreen,
                                ),
                              ),
                              AppSpacing.hMd,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      role.label,
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      role.description,
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedScale(
                                scale: selected ? 1 : 0.85,
                                duration: const Duration(milliseconds: 180),
                                child: Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  size: 20,
                                  color: selected ? brand.accentGreen : brand.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                AppSpacing.vSm,
                TextFormField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                  onChanged: (_) {
                    ref.read(authControllerProvider.notifier).clearError();
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: '6+ characters with letter & number',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) =>
                      AuthValidators.validatePassword(v, requireComplexity: true),
                ),
                PasswordStrengthMeter(password: _passwordController.text),
                AppSpacing.vMd,
                TextFormField(
                  controller: _confirmController,
                  focusNode: _confirmFocus,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  onChanged: (_) =>
                      ref.read(authControllerProvider.notifier).clearError(),
                  decoration: const InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: Icon(Icons.verified_user_outlined),
                  ),
                  validator: (v) => AuthValidators.validateConfirmPassword(
                    v,
                    _passwordController.text,
                  ),
                ),
                AppSpacing.vLg,
                FilledButton.icon(
                  onPressed: authState.isLoading ? null : _submit,
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: authState.isLoading
                        ? const SizedBox(
                            key: ValueKey('reg-spinner'),
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.person_add_alt_1_rounded,
                            key: ValueKey('reg-icon'),
                            color: AssetraPalette.goldBright,
                          ),
                  ),
                  label: Text(
                    authState.isLoading ? 'Creating Account...' : 'Create Account',
                  ),
                ),
                AppSpacing.vMd,
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(authControllerProvider.notifier).clearError();
                        context.pop();
                      },
                      child: const Text('Sign In'),
                    ),
                  ],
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
