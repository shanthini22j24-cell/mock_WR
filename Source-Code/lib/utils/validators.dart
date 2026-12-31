abstract final class Validators {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _mobilePattern = RegExp(r'^\+?[0-9 ()-]{7,20}$');

  static String? requiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredText(value, 'Email address');
    if (requiredError != null) {
      return requiredError;
    }
    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? loginPassword(String? value) =>
      requiredText(value, 'Password');

  static String? registrationPassword(String? value) {
    final requiredError = requiredText(value, 'Password');
    if (requiredError != null) {
      return requiredError;
    }
    if (value!.length < 8) {
      return 'Use at least 8 characters.';
    }
    return null;
  }

  static String? optionalMobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    if (!_mobilePattern.hasMatch(value.trim())) {
      return 'Enter a valid mobile number.';
    }
    return null;
  }
}
