import 'dart:math';

class PollCodeService {
  // Characters to use in poll code (excluding similar looking characters)
  static const String _chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _random = Random();

  // Generate a unique 6-digit poll code
  static String generatePollCode() {
    String code = '';
    for (int i = 0; i < 6; i++) {
      code += _chars[_random.nextInt(_chars.length)];
    }
    return code;
  }

  // Validate poll code format
  static bool isValidPollCode(String code) {
    if (code.length != 6) return false;
    
    final validChars = RegExp(r'^[A-Z0-9]{6}$');
    return validChars.hasMatch(code.toUpperCase());
  }

  // Format poll code for display (e.g., "ABC 123")
  static String formatPollCode(String code) {
    if (code.length == 6) {
      return '${code.substring(0, 3)} ${code.substring(3)}';
    }
    return code;
  }
}
