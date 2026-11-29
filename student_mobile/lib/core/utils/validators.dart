import '../constants/app_constants.dart';

/// Client-side validation for instant feedback only.
/// The backend re-validates everything — this is UX, not security.
abstract final class Validators {
  static String? required(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? name(String? value) {
    final String? requiredError = required(value, label: 'Name');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? email(String? value) {
    final String? requiredError = required(value, label: 'Email');
    if (requiredError != null) return requiredError;
    final RegExp emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value!.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? value) {
    final String? requiredError = required(value, label: 'Phone number');
    if (requiredError != null) return requiredError;
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value!.trim())) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  static String? password(String? value) {
    final String? requiredError = required(value, label: 'Password');
    if (requiredError != null) return requiredError;
    if (value!.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? quantity(int? value) {
    if (value == null ||
        value < AppConstants.minQuantityPerItem ||
        value > AppConstants.maxQuantityPerItem) {
      return 'Quantity must be between ${AppConstants.minQuantityPerItem} and '
          '${AppConstants.maxQuantityPerItem}';
    }
    return null;
  }
}
