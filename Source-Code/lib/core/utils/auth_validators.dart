import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Password quality analysis result for interactive registration/reset meters.
class PasswordStrength {
  const PasswordStrength({
    required this.score,
    required this.label,
    required this.color,
    required this.hasMinLength,
    required this.hasLetter,
    required this.hasDigit,
    required this.hasSymbolOrUpper,
  });

  final int score; // 0..4
  final String label;
  final Color color;
  final bool hasMinLength;
  final bool hasLetter;
  final bool hasDigit;
  final bool hasSymbolOrUpper;

  double get fraction => (score / 4).clamp(0.0, 1.0);
}

/// Shared form validation rules across Login, Registration, and Password Reset.
abstract final class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? validateName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter your full name';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(trimmed)) {
      return 'Name must contain letters';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty || !_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value, {bool requireComplexity = false}) {
    final text = value ?? '';
    if (text.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (requireComplexity) {
      final hasLetter = RegExp(r'[A-Za-z]').hasMatch(text);
      final hasDigit = RegExp(r'[0-9]').hasMatch(text);
      if (!hasLetter || !hasDigit) {
        return 'Include at least one letter and one number';
      }
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) {
      return 'Confirm your password';
    }
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateResetCode(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter the verification code';
    }
    if (trimmed.length < 4) {
      return 'Verification code is too short';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (!RegExp(r'^[0-9+\-().\s]+$').hasMatch(trimmed)) {
      return 'Phone number contains invalid characters';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 7 || digitsOnly.length > 15) {
      return 'Enter a valid phone number (7-15 digits)';
    }
    return null;
  }

  static PasswordStrength evaluatePassword(String value) {
    final hasMinLength = value.length >= 6;
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
    final hasDigit = RegExp(r'[0-9]').hasMatch(value);
    final hasSymbolOrUpper =
        RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[^A-Za-z0-9]').hasMatch(value) ||
            value.length >= 10;

    int score = 0;
    if (hasMinLength) score++;
    if (hasLetter) score++;
    if (hasDigit) score++;
    if (hasSymbolOrUpper) score++;

    return switch (score) {
      0 || 1 => PasswordStrength(
          score: score,
          label: 'Weak',
          color: AssetraPalette.dangerCrimson,
          hasMinLength: hasMinLength,
          hasLetter: hasLetter,
          hasDigit: hasDigit,
          hasSymbolOrUpper: hasSymbolOrUpper,
        ),
      2 => PasswordStrength(
          score: score,
          label: 'Fair',
          color: AssetraPalette.warningAmber,
          hasMinLength: hasMinLength,
          hasLetter: hasLetter,
          hasDigit: hasDigit,
          hasSymbolOrUpper: hasSymbolOrUpper,
        ),
      3 => PasswordStrength(
          score: score,
          label: 'Good',
          color: AssetraPalette.forestMid,
          hasMinLength: hasMinLength,
          hasLetter: hasLetter,
          hasDigit: hasDigit,
          hasSymbolOrUpper: hasSymbolOrUpper,
        ),
      _ => PasswordStrength(
          score: score,
          label: 'Strong',
          color: AssetraPalette.forestPrimary,
          hasMinLength: hasMinLength,
          hasLetter: hasLetter,
          hasDigit: hasDigit,
          hasSymbolOrUpper: hasSymbolOrUpper,
        ),
    };
  }
}
