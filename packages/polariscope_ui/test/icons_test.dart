// ignore_for_file: implementation_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/icons.dart' show svgPath;

void main() {
  test('every icon parses to a path inside its 24 box', () {
    for (final icon in [
      PolariscopeIcons.check,
      PolariscopeIcons.sun,
      PolariscopeIcons.settings,
      PolariscopeIcons.chart,
      PolariscopeIcons.busy,
    ]) {
      final b = svgPath(icon.path).getBounds();
      expect(b.isEmpty, isFalse);
      expect(b.left, greaterThanOrEqualTo(-0.5));
      expect(b.right, lessThanOrEqualTo(24.5));
    }
  });

  test('a number after a close is an error, not a hang', () {
    expect(() => svgPath('M0 0L4 4Z 3 3'), throwsFormatException);
  });
}
