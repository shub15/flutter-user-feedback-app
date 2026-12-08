/// Shared form validators used by the feedback flow.
class Validators {
  const Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[\w.!#$%&’*+/=?^`{|}~-]+@[\w-]+(?:\.[\w-]+)+$',
  );

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name.';
    }
    if (value.trim().length < 2) {
      return 'Name looks a little short.';
    }
    return null;
  }

  static String? email(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Please enter an email address.';
    }
    if (!_emailPattern.hasMatch(email)) {
      return 'That email address doesn’t look right.';
    }
    return null;
  }

  static String? contact(String? value) {
    final String contact = value?.trim() ?? '';
    if (contact.isEmpty) {
      return 'Please enter a contact number.';
    }
    final String digits = contact.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid contact number.';
    }
    if (!RegExp(r'^[+()0-9\s-]+$').hasMatch(contact)) {
      return 'Use digits, spaces, +, - or parentheses only.';
    }
    return null;
  }

  static String? issueTitle(String? value) {
    final String title = value?.trim() ?? '';
    if (title.isEmpty) {
      return 'Give the issue a short title.';
    }
    if (title.length < 4) {
      return 'Add a little more detail to the title.';
    }
    return null;
  }

  static String? description(String? value) {
    final String description = value?.trim() ?? '';
    if (description.isEmpty) {
      return 'Please describe what happened.';
    }
    if (description.length < 12) {
      return 'A few more details will help us understand the issue.';
    }
    return null;
  }
}
