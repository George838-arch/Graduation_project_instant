/// Pure, dependency-free form validation.
///
/// These are UI checks only; a real backend must re-validate every value.
abstract final class Validators {
  static String? requiredField(String? value, {String message = 'This field is required'}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? name(String? value, {String label = 'name'}) {
    final String? missing = requiredField(value, message: 'Enter your $label');
    if (missing != null) {
      return missing;
    }
    final String trimmed = value!.trim();
    if (trimmed.length < 2) {
      return 'Enter at least 2 characters';
    }
    if (trimmed.length > 40) {
      return 'Keep it under 40 characters';
    }
    if (RegExp(r'[0-9]').hasMatch(trimmed)) {
      return 'Numbers are not allowed here';
    }
    return null;
  }

  static String? email(String? value) {
    final String? missing = requiredField(value, message: 'Enter your email');
    if (missing != null) {
      return missing;
    }
    final String trimmed = value!.trim();
    final RegExp pattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    if (!pattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Egyptian mobile numbers: 010/011/012/015 followed by 8 digits.
  static String? phone(String? value) {
    final String? missing = requiredField(value, message: 'Enter your phone number');
    if (missing != null) {
      return missing;
    }
    final String digits = value!.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(digits)) {
      return 'Use 11 digits, e.g. 01012345678';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter a password';
    }
    if (value.length < 8) {
      return 'Use at least 8 characters';
    }
    if (value.length > 64) {
      return 'Use at most 64 characters';
    }
    final bool hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
    final bool hasDigit = RegExp(r'[0-9]').hasMatch(value);
    if (!hasLetter || !hasDigit) {
      return 'Mix letters and numbers';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? city(String? value) {
    return requiredField(value, message: 'Enter your city');
  }

  static String? street(String? value) {
    final String? missing = requiredField(value, message: 'Enter your street');
    if (missing != null) {
      return missing;
    }
    if (value!.trim().length < 3) {
      return 'Street name is too short';
    }
    return null;
  }

  static String? building(String? value) {
    final String? missing = requiredField(value, message: 'Enter building details');
    if (missing != null) {
      return missing;
    }
    if (!RegExp(r'^[A-Za-z0-9\s,./-]{1,20}$').hasMatch(value!.trim())) {
      return 'Use letters, numbers or - / .';
    }
    return null;
  }
}
