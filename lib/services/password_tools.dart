import 'dart:math';

class PasswordStrength {
  const PasswordStrength({
    required this.score,
    required this.label,
    required this.suggestions,
  });

  final int score;
  final String label;
  final List<String> suggestions;
}

class PasswordTools {
  PasswordTools._();

  static const String lower = 'abcdefghijklmnopqrstuvwxyz';
  static const String upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String digits = '0123456789';
  static const String symbols = '!@#\$%^&*()-_=+[]{};:,.<>?/';

  static String generate({
    int length = 16,
    bool useUpper = true,
    bool useLower = true,
    bool useDigits = true,
    bool useSymbols = true,
  }) {
    final pools = <String>[
      if (useUpper) upper,
      if (useLower) lower,
      if (useDigits) digits,
      if (useSymbols) symbols,
    ];
    if (pools.isEmpty) return '';
    final random = Random.secure();
    final all = pools.join();
    final required = <String>[
      if (useUpper) upper[random.nextInt(upper.length)],
      if (useLower) lower[random.nextInt(lower.length)],
      if (useDigits) digits[random.nextInt(digits.length)],
      if (useSymbols) symbols[random.nextInt(symbols.length)],
    ];
    final chars = List<String>.from(required);
    while (chars.length < length) {
      chars.add(all[random.nextInt(all.length)]);
    }
    chars.shuffle(random);
    return chars.take(length).join();
  }

  static PasswordStrength check(String password) {
    final suggestions = <String>[];
    var score = 0;

    if (password.length >= 8) {
      score += 1;
    } else {
      suggestions.add('Use at least 8 characters');
    }
    if (password.length >= 12) score += 1;
    if (password.length >= 16) score += 1;

    final hasLower = password.contains(RegExp('[a-z]'));
    final hasUpper = password.contains(RegExp('[A-Z]'));
    final hasDigit = password.contains(RegExp('[0-9]'));
    final hasSymbol = password.contains(RegExp(r'[^A-Za-z0-9]'));

    var classes = 0;
    if (hasLower) classes++;
    if (hasUpper) classes++;
    if (hasDigit) classes++;
    if (hasSymbol) classes++;

    if (classes >= 3) {
      score += 1;
    } else {
      suggestions.add('Mix letters, numbers, and symbols');
    }

    if (RegExp(r'(.)\1{2,}').hasMatch(password)) {
      suggestions.add('Avoid repeated characters');
    }
    if (RegExp(r'(0123|1234|abcd|qwer|password)', caseSensitive: false)
        .hasMatch(password)) {
      suggestions.add('Avoid common patterns');
    }

    final clamped = score.clamp(0, 4);
    final label = switch (clamped) {
      0 => 'Weak',
      1 => 'Fair',
      2 => 'Good',
      3 => 'Strong',
      _ => 'Very strong',
    };
    return PasswordStrength(
      score: clamped,
      label: label,
      suggestions: suggestions,
    );
  }
}
