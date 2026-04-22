String? validateName(String? val) {
  if (val == null || val.isEmpty) {
    return 'Name is required';
  }
  if (val.length < 3) {
    return 'Name must be at least 3 characters long';
  }
  if (val.length > 50) {
    return 'Name must be at most 50 characters long';
  }
  return null;
}

String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'Email is required';
  }

  final emailRegex = RegExp(
    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
  );

  if (!emailRegex.hasMatch(value)) {
    return 'Please enter a valid email address';
  }

  return null;
}

String? validateEgyptianPhone(String? value) {
  if (value == null || value.isEmpty) {
    return 'Phone number is required';
  }

  final phone = value.replaceAll(
    RegExp(r'[\s\-\(\)\+]'),
    '',
  );

  final egyptianRegex = RegExp(
    r'^(010|011|012|015)[0-9]{8}$',
  );

  if (!egyptianRegex.hasMatch(phone)) {
    return 'Enter a valid Egyptian phone number';
  }

  return null;
}

String? validatePassword(String? val) {
  if (val == null || val.isEmpty) {
    return 'Password is required';
  }
  if (val.length < 6) {
    return 'Password must be at least 6 characters long';
  }
  return null;
}

String? validateConfirmPassword(String? val, String password) {
  if (val == null || val.isEmpty) {
    return 'Confirm Password is required';
  }

  if (val.length < 6) {
    return 'Password must be at least 6 characters long';
  }

  if (val != password) {
    return 'Passwords do not match';
  }

  return null;
}