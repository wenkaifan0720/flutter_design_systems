// Press and release on the frequent controls settle within about 150 ms (family 1.0, call 16): the look's press is a
// timed ease, NeumorphicMotion.press (150 ms), not a spring with a tail. Measured frame by frame, 1 ms apart, from the
// first frame the finger asks for to the last, held and let go. Printed (SETTLE) for the READY.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

/// Over 600 ms, 1 ms apart: when an animation first runs (a ticker's callback), and how long one keeps running (a press may start
/// after the platform's short tap-down wait).
Future<({int start, int run})> _settle(WidgetTester tester) async {
  int? first;
  var last = 0;
  for (var ms = 0; ms < 600; ms++) {
    await tester.pump(const Duration(milliseconds: 1));
    if (tester.binding.transientCallbackCount > 0) {
      first ??= ms;
      last = ms;
    }
  }
  return (start: first ?? 0, run: first == null ? 0 : last - first + 1);
}

void main() {
  final controls = <String, Widget Function()>{
    'button': () =>
        NeumorphicButton(onPressed: () {}, child: const Text('Save')),
    'icon button': () => NeumorphicIconButton(
      const Icon(NeumorphicGlyphs.plus),
      semanticLabel: 'Add',
      onPressed: () {},
    ),
    'round button': () => NeumorphicRoundButton(
      const Icon(NeumorphicGlyphs.plus),
      semanticLabel: 'Add',
      onPressed: () {},
    ),
    'chip': () => NeumorphicChip(label: const Text('All'), onPressed: () {}),
    'checkbox': () => NeumorphicCheckbox(
      value: false,
      semanticLabel: 'Agree',
      onChanged: (_) {},
    ),
    'check row': () => NeumorphicCheckRow(
      value: false,
      label: const Text('Agree'),
      onChanged: (_) {},
    ),
    'switch': () => NeumorphicSwitch(value: false, onChanged: (_) {}),
    'segments': () => NeumorphicSegmentedButton<String>(
      semanticLabel: 'Period',
      value: 'day',
      segments: const [
        NeumorphicButtonSegment('day', label: Text('Day')),
        NeumorphicButtonSegment('week', label: Text('Week')),
      ],
      onChanged: (_) {},
    ),
    'list tile': () =>
        NeumorphicListTile(title: const Text('Open'), onPressed: () {}),
  };
  for (final MapEntry(key: name, value: build) in controls.entries) {
    testWidgets('$name: press and release settle within about 150 ms', (
      tester,
    ) async {
      final control = build();
      await tester.pumpWidget(NeumorphicApp(home: Center(child: control)));
      await tester.pumpAndSettle();
      // Segments press where a segment is, not on the line between two.
      final finger = await tester.startGesture(
        tester.getCenter(
          name == 'segments' ? find.text('Week') : find.byWidget(control),
        ),
      );
      final press = await _settle(tester);
      await finger.up();
      final release = await _settle(tester);
      debugPrint(
        'SETTLE $name: press starts at ${press.start} ms, runs ${press.run} ms; '
        'release starts at ${release.start} ms, runs ${release.run} ms',
      );
      expect(press.run, greaterThan(0), reason: '$name press moves');
      expect(release.run, greaterThan(0), reason: '$name release moves');
      expect(press.run, lessThanOrEqualTo(170), reason: '$name press');
      expect(release.run, lessThanOrEqualTo(170), reason: '$name release');
      await tester.pumpAndSettle();
    });
  }
}
