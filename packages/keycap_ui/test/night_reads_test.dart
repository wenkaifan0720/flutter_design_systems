// By night as by day (state audit round 2, F1 and F2): an open list's
// highlighted row stands on a plate that reads against the panel, and a
// checkbox, a switch's slot and a field's well show their edge 3:1 from the
// case.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');

Widget _app(Brightness brightness, Widget child, {bool panel = false}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: keycapPages,
      debugShowCheckedModeBanner: false,
      builder: (context, app) =>
          KeycapHost(brightness: brightness, child: app!),
      home: KeycapScreen(
        body: Align(
          alignment: Alignment.topCenter,
          child: RepaintBoundary(
            key: _frame,
            child: Builder(
              builder: (context) => ColoredBox(
                color: KeycapTheme.of(context).colors.background,
                child: Padding(padding: const EdgeInsets.all(16), child: child),
              ),
            ),
          ),
        ),
      ),
    );

Widget _row({required bool highlighted}) => SizedBox(
  width: 280,
  child: KeycapMenuPanel(
    scroll: false,
    child: KeycapMenuRow(
      label: const Text('Rename'),
      height: 40,
      highlighted: highlighted,
      trailing: const Text('F2'),
    ),
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('an open list\'s highlighted row reads against the panel, '
        'in ${brightness.name}', (tester) async {
      await tester.pumpWidget(_app(brightness, _row(highlighted: false)));
      await tester.pumpAndSettle();
      final rest = await paintedPixels(tester, find.byKey(_frame));
      await tester.pumpWidget(_app(brightness, _row(highlighted: true)));
      await tester.pumpAndSettle();
      final lit = await paintedPixels(tester, find.byKey(_frame));
      final change = paintedChange(rest, lit);
      expect(change, readsAtAGlance, reason: '$change');
    });

    testWidgets('a row\'s end stays 4.5:1 on the highlighted plate, '
        'in ${brightness.name}', (tester) async {
      await tester.pumpWidget(_app(brightness, _row(highlighted: true)));
      await tester.pumpAndSettle();
      final c = KeycapTheme.of(tester.element(find.text('F2'))).colors;
      final plate = tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text('F2'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((b) => (b.decoration as BoxDecoration?)?.color)
          .firstWhere((color) => color != null && color.a == 1)!;
      final words = DefaultTextStyle.of(tester.element(find.text('F2')))
          .style
          .color!;
      double lum(Color x) => paintedLuminance(
        (x.r * 255).round(),
        (x.g * 255).round(),
        (x.b * 255).round(),
      );
      expect(plate, isNot(c.panel));
      expect(paintedRatio(lum(words), lum(plate)), greaterThanOrEqualTo(4.5));
    });

    // By day a key stands off the case by its walls and its shadow; by night
    // those sink into the dark case and the edge carries the outline.
    if (brightness == Brightness.light) continue;
    for (final (name, part) in <(String, Widget)>[
      ('a checkbox', KeycapCheckbox(value: false, onChanged: (_) {})),
      ('a switch', KeycapSwitch(value: false, onChanged: (_) {})),
      ('a text field', const SizedBox(width: 240, child: KeycapTextField())),
    ]) {
      testWidgets('$name shows its edge 3:1 from the case by night', (
        tester,
      ) async {
        await tester.pumpWidget(_app(brightness, part));
        await tester.pumpAndSettle();
        final pixels = await paintedPixels(tester, find.byKey(_frame));
        final c = KeycapTheme.of(tester.element(find.byKey(_frame))).colors;
        // Its outline is about 1% of the frame or more: a share of the
        // frame that far from the case is the outline reading.
        expect(
          paintedShareAt(pixels, c.background, 3),
          greaterThanOrEqualTo(0.8),
        );
      });
    }
  }
}
