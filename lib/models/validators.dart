final RegExp _lettersOnlyRegex = RegExp(r'^[\p{L}\s]+$', unicode: true);

class Validators {
  static String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? nameOnlyLetters(String? value) {
    final reqError = requiredField(value, 'Full Name');
    if (reqError != null) return reqError;
    if (!_lettersOnlyRegex.hasMatch(value!.trim())) {
      return 'Full Name can only contain letters and spaces';
    }
    return null;
  }

  static String? mobileMin11Digits(String? value) {
    final reqError = requiredField(value, 'Mobile Number');
    if (reqError != null) return reqError;
    final digitsOnly = value!.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 11) {
      return 'Mobile Number must be at least 11 digits';
    }
    return null;
  }
}

String? validateRequired(String? value, String label) {
  if (value == null || value.trim().isEmpty) {
    return '$label is required.';
  }
  return null;
}

String? validateYearOfStudy(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Year of study is required.';
  final year = int.tryParse(text);
  if (year == null || year < 1 || year > 7) {
    return 'Enter a valid year (1-7).';
  }
  return null;
}
