String? validateUsername(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Enter your username';
  if (v.length < 3) return 'At least 3 characters';
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Enter your password';
  if (v.length < 4) return 'At least 4 characters';
  return null;
}
