import 'package:flutter/foundation.dart';

final _pixels = RegExp(r'([\d.]+(?:e[+-]?\d+)?) pixels');

/// Whether anybody sees what [error] says: an overflow of less than a tenth of a pixel
/// comes from adding up fractions, and nothing is cut by it.
bool isSeen(FlutterErrorDetails error) {
  final said = error.exceptionAsString().split('\n').first;
  if (!said.contains(' overflowed by ')) return true;
  return _pixels.allMatches(said).any((by) => double.parse(by[1]!) >= .1);
}
