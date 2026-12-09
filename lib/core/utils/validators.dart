class AppValidators {
  AppValidators._();

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? positiveNumber(String? value, String fieldName, {bool allowZero = false}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Please enter a valid number';
    }
    if (allowZero && parsed < 0) {
      return '$fieldName cannot be negative';
    }
    if (!allowZero && parsed <= 0) {
      return '$fieldName must be greater than zero';
    }
    return null;
  }

  static String? optionalPositiveNumber(String? value, String fieldName, {bool allowZero = true}) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null) {
      return 'Please enter a valid number';
    }
    if (allowZero && parsed < 0) {
      return '$fieldName cannot be negative';
    }
    if (!allowZero && parsed <= 0) {
      return '$fieldName must be greater than zero';
    }
    return null;
  }

  static String? modelYear(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Model year is required';
    }
    final year = int.tryParse(value.trim());
    final currentYear = DateTime.now().year;
    if (year == null || year < 1886 || year > currentYear + 2) {
      return 'Enter a valid model year (1886 - ${currentYear + 2})';
    }
    return null;
  }

  static String? vin(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional
    }
    final clean = value.trim().toUpperCase();
    if (clean.length != 17) {
      return 'VIN must be exactly 17 characters if entered';
    }
    // VIN cannot contain I, O, or Q
    if (clean.contains(RegExp(r'[IOQ]'))) {
      return 'VIN cannot contain letters I, O, or Q';
    }
    return null;
  }

  /// Validates the North American (FMVSS 115 / ISO 3779) 9th-position VIN check digit.
  static bool isValidNorthAmericanVinCheckDigit(String? value) {
    if (value == null) return false;
    final clean = value.trim().toUpperCase();
    if (clean.length != 17 || clean.contains(RegExp(r'[^A-HJ-NPR-Z0-9]'))) {
      return false;
    }
    const translit = <String, int>{
      'A': 1, 'B': 2, 'C': 3, 'D': 4, 'E': 5, 'F': 6, 'G': 7, 'H': 8,
      'J': 1, 'K': 2, 'L': 3, 'M': 4, 'N': 5, 'P': 7, 'R': 9,
      'S': 2, 'T': 3, 'U': 4, 'V': 5, 'W': 6, 'X': 7, 'Y': 8, 'Z': 9,
      '0': 0, '1': 1, '2': 2, '3': 3, '4': 4, '5': 5, '6': 6, '7': 7, '8': 8, '9': 9,
    };
    const weights = [8, 7, 6, 5, 4, 3, 2, 10, 0, 9, 8, 7, 6, 5, 4, 3, 2];
    var sum = 0;
    for (var i = 0; i < 17; i++) {
      final v = translit[clean[i]];
      if (v == null) return false;
      sum += v * weights[i];
    }
    final rem = sum % 11;
    final expected = rem == 10 ? 'X' : '$rem';
    return clean[8] == expected;
  }

  /// Decodes model year from a 17-character North American VIN (10th char + 7th char decade indicator).
  static int? decodeVinModelYear(String? value) {
    if (value == null) return null;
    final clean = value.trim().toUpperCase();
    if (clean.length != 17) return null;
    const codes = 'ABCDEFGHJKLMNPRSTVWXY123456789';
    final idx = codes.indexOf(clean[9]);
    if (idx < 0) return null;
    // 7th character is numeric for 1980-2009 and alphabetic for 2010-2039
    final is2010Plus = RegExp(r'[A-Z]').hasMatch(clean[6]);
    return (is2010Plus ? 2010 : 1980) + idx;
  }

  static String? licensePlate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'License plate is required';
    }
    if (value.trim().length < 2 || value.trim().length > 15) {
      return 'License plate must be between 2 and 15 characters';
    }
    return null;
  }
}
