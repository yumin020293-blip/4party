import 'dart:math';

class IdentificationCodeGenerator {
  static String generateCode() {
    final random = Random();
    final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final numbers = '0123456789';
    
    // Generate 3 random letters + 3 random numbers
    final code = StringBuffer();
    
    // Add 3 random letters
    for (int i = 0; i < 3; i++) {
      code.write(letters[random.nextInt(letters.length)]);
    }
    
    // Add 3 random numbers
    for (int i = 0; i < 3; i++) {
      code.write(numbers[random.nextInt(numbers.length)]);
    }
    
    return code.toString();
  }
  
  static String generateDisplayCode(String baseCode) {
    // Format as XXX-XXX (letters-numbers)
    if (baseCode.length >= 6) {
      return '${baseCode.substring(0, 3)}-${baseCode.substring(3, 6)}';
    }
    return baseCode;
  }
}
