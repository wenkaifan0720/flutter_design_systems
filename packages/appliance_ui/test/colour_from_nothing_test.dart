// A colour that comes from nothing is itself from the start. The chosen row of a menu turned pink before it turned grey: at
// rest it has no colour, and that was written as a clear orange.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('and when it goes', () {
    final colors = ApplianceThemeData.light().colors;
    final nothing = ApplianceSurfaceDecoration(
      top: colors.signal.withValues(alpha: 0),
      bottom: colors.signal.withValues(alpha: 0),
    );
    final down = ApplianceSurfaceDecoration.keyDown(colors)
        .copyWith(focus: colors.focus, edge: colors.danger);
    void same(Color now, Color full) => expect(
      now.withValues(alpha: 1),
      isSameColorAs(full.withValues(alpha: 1), threshold: 0.005),
    );
    for (final t in [0.1, 0.5, 0.9]) {
      for (final now in [
        ApplianceSurfaceDecoration.lerp(nothing, down, t),
        ApplianceSurfaceDecoration.lerp(down, nothing, 1 - t),
      ]) {
        expect(now.top.a, closeTo(down.top.a * t, 0.01));
        same(now.top, down.top);
        same(now.bottom, down.bottom);
        same(now.foreground, down.foreground);
        same(now.focus, down.focus);
        same(now.edge, down.edge);
      }
    }
  });
}
