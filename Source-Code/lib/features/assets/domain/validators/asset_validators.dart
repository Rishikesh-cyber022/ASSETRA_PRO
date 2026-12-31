import '../entities/community_asset.dart';

/// Shared form validation rules for registering and editing community assets.
abstract final class AssetFormValidators {
  static String? validateName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length < 3) {
      return 'Enter an asset name (at least 3 characters)';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(trimmed)) {
      return 'Asset name must include letters';
    }
    if (trimmed.length > 80) {
      return 'Keep asset name under 80 characters';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length < 10) {
      return 'Provide at least 10 characters of description & usage notes';
    }
    if (trimmed.length > 400) {
      return 'Keep description under 400 characters';
    }
    return null;
  }

  static String? validateLocationName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length < 3) {
      return 'Enter a location, address, or landmark (3+ characters)';
    }
    if (trimmed.length > 100) {
      return 'Keep location name under 100 characters';
    }
    return null;
  }

  static String? validateLatitude(String? value) {
    final trimmed = (value ?? '').trim();
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed.isNaN || parsed < -90 || parsed > 90) {
      return 'Latitude must be between -90 and 90';
    }
    return null;
  }

  static String? validateLongitude(String? value) {
    final trimmed = (value ?? '').trim();
    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed.isNaN || parsed < -180 || parsed > 180) {
      return 'Longitude must be between -180 and 180';
    }
    return null;
  }

  static String? validateCategory(AssetCategory? value) {
    if (value == null) return 'Select an asset category';
    return null;
  }

  static String? validateCondition(AssetCondition? value) {
    if (value == null) return 'Select current asset condition';
    return null;
  }

  static String? validateAvailability(AssetAvailability? value) {
    if (value == null) return 'Select availability status';
    return null;
  }
}
