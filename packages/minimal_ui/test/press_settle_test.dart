// Press and release on the frequent controls settle within about 150 ms
// (family 1.0, call 16): Minimal's press is a state layer and its moves are
// timed eases (MinimalMotion.fast, 90 ms; base, 120 ms), never a spring with a
// tail. Measured frame by frame, 1 ms apart, from the first frame the finger
// asks for to the last, held and let go. Printed (SETTLE) for the READY.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Over 600 ms, 1 ms apart: when an animation first runs (a ticker's
/// callback), and how long one keeps running.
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
    'button': () => MinimalButton(onPressed: () {}, child: const Text('Save')),
    'icon button': () => MinimalIconButton(
      const Icon(LucideIcons.plus),
      semanticLabel: 'Add',
      onPressed: () {},
    ),
    'chip': () => MinimalChip(const Text('All'), onPressed: () {}),
    'checkbox': () => MinimalCheckbox(value: false, onChanged: (_) {}),
    'switch': () => MinimalSwitch(value: false, onChanged: (_) {}),
    'segments': () => MinimalSegmentedButton<String>(
      semanticLabel: 'Period',
      value: 'day',
      expand: false,
      segments: [
        const MinimalButtonSegment('day', Text('Day')),
        const MinimalButtonSegment('week', Text('Week')),
      ],
      onChanged: (_) {},
    ),
    'list tile': () => MinimalListTile(title: const Text('Open'), onTap: () {}),
  };
  for (final MapEntry(key: name, value: build) in controls.entries) {
    testWidgets('$name: press and release settle within about 150 ms', (
      tester,
    ) async {
      final control = build();
      await tester.pumpWidget(
        MinimalApp(
          home: Center(
            child: SizedBox(width: 320, child: Center(child: control)),
          ),
        ),
      );
      await tester.pumpAndSettle();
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
      expect(press.run, lessThanOrEqualTo(170), reason: '$name press');
      expect(release.run, lessThanOrEqualTo(170), reason: '$name release');
      await tester.pumpAndSettle();
    });
  }
}
