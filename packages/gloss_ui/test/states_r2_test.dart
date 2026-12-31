// Round 2 of the state audit: by night a row pressed into the dark glass
// still reads, as strongly as by day (a list's rows, a tree's).
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_parts.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  required Brightness brightness,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(500, 400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    stage(
      GlossApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [row] draws while a finger is held on it, against its rest.
Future<PaintChange> _pressed(WidgetTester tester, Finder row) async {
  final rest = await paintOf(tester, row);
  final finger = await tester.startGesture(
    tester.getCenter(row),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  final held = await paintOf(tester, row);
  await finger.up();
  await tester.pumpAndSettle();
  await tester.pumpWidget(const SizedBox());
  return held.since(rest);
}

Widget _list() => GlossWell(
  children: [
    GlossListTile(title: const Text('Wi-Fi'), onTap: () {}),
    GlossListTile(title: const Text('Bluetooth'), onTap: () {}),
  ],
);

Widget _tree() => SizedBox(
  height: 200,
  child: GlossTree<String>(
    controller: _forThisTest(
      GlossTreeController<String>(
        roots: const ['Projects', 'Archive'],
        childrenOf: (_) => const [],
      ),
    ),
    labelOf: (n) => n,
    semanticLabel: 'Files',
  ),
);

/// [made], disposed of when the test is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void main() {
  for (final direction in TextDirection.values) {
    final way = direction.name;
    for (final (name, part, row) in [
      ('list row', _list, () => find.byType(GlossListTile).first),
      (
        'tree row',
        _tree,
        () => find
            .ancestor(
              of: find.text('Projects'),
              matching: find.byType(RawButton),
            )
            .first,
      ),
    ]) {
      testWidgets('by night a pressed $name reads as by day ($way)', (
        tester,
      ) async {
        final change = <PaintChange>[];
        for (final brightness in [Brightness.light, Brightness.dark]) {
          await _show(
            tester,
            part(),
            brightness: brightness,
            direction: direction,
          );
          change.add(await _pressed(tester, row()));
        }
        final [day, night] = change;
        expect(day.drawn, isTrue, reason: 'day: $day');
        expect(
          night.mean,
          greaterThanOrEqualTo(0.75 * day.mean),
          reason: 'day: $day, night: $night',
        );
        expect(
          night.most,
          greaterThanOrEqualTo(0.75 * day.most),
          reason: 'day: $day, night: $night',
        );
      });
    }
  }
}
