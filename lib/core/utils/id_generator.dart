import 'dart:math';

class IdGenerator {
  IdGenerator._();

  static final Random _random = Random.secure();

  /// Generates a time-ordered unique ID string
  static String generate([String prefix = '']) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomPart = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final micro = DateTime.now().microsecondsSinceEpoch % 1000;
    final suffix = micro.toRadixString(16).padLeft(3, '0');
    
    if (prefix.isNotEmpty) {
      return '${prefix}_${timestamp}_$randomPart$suffix';
    }
    return '${timestamp}_$randomPart$suffix';
  }
}
