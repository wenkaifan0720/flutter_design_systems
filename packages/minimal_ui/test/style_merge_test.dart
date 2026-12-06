// MinimalStyle.merge keeps a slot whole, as ButtonStyle.merge does: a style
// that sets a fill only for a press keeps no fill at rest, even over one that
// sets it. Falling through
// within a slot is MinimalStyle.layered's (ui_core's RawStyle.layered).
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);

void main() {
  final pressedOnly = MinimalStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed) ? _red : null,
    ),
  );
  const everywhere = MinimalStyle(
    backgroundColor: WidgetStatePropertyAll(_blue),
  );

  test('merge keeps the first style\'s slot whole', () {
    final merged = pressedOnly.merge(everywhere);
    expect(merged.backgroundColor!.resolve({WidgetState.pressed}), _red);
    expect(merged.backgroundColor!.resolve(const {}), isNull);
  });

  test('layered falls through within a slot', () {
    final layered = MinimalStyle.layered([pressedOnly, everywhere]);
    expect(layered.backgroundColor!.resolve({WidgetState.pressed}), _red);
    expect(layered.backgroundColor!.resolve(const {}), _blue);
  });

  test('first reads the layers in order, state by state', () {
    final layers = [pressedOnly, everywhere];
    expect(
      MinimalStyle.first(layers, (s) => s.backgroundColor, {
        WidgetState.pressed,
      }),
      _red,
    );
    expect(
      MinimalStyle.first(layers, (s) => s.backgroundColor, const {}),
      _blue,
    );
  });
}
