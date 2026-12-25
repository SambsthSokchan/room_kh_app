/// Reusable form field validators for auth and profile forms.
class Validators {
  Validators._();

  static String? requiredField(String? value, String message) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  static String? email(
    String? value, {
    required String requiredMessage,
    required String invalidMessage,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return requiredMessage;
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(text)) return invalidMessage;
    return null;
  }

  static String? password(
    String? value, {
    required String minLengthMessage,
    int minLength = 6,
  }) {
    if (value == null || value.length < minLength) {
      return minLengthMessage;
    }
    return null;
  }

  static String? confirmPassword(
    String? value,
    String original, {
    required String mismatchMessage,
  }) {
    if (value != original) {
      return mismatchMessage;
    }
    return null;
  }

  static String? otpCode(
    String? value, {
    required String requiredMessage,
    required String invalidMessage,
    int length = 6,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return requiredMessage;
    if (!RegExp('^\\d{$length}\$').hasMatch(text)) {
      return invalidMessage;
    }
    return null;
  }
}
