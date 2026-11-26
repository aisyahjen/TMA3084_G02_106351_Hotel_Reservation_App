class BookingValidators {
  static String? validateGuestName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }

    if (value.trim().length < 3) {
      return 'Name must have at least 3 characters';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }

    if (!RegExp(r'^\d{10,11}$').hasMatch(value.trim())) {
      return 'Use 10 or 11 digits, numbers only';
    }

    return null;
  }

  static String? validateCheckInDate(DateTime? value) {
    if (value == null) {
      return 'Please select a check-in date';
    }

    return null;
  }

  static String? validatePolicy(bool? accepted) {
    if (accepted != true) {
      return 'Please accept the hotel policy';
    }

    return null;
  }
}
