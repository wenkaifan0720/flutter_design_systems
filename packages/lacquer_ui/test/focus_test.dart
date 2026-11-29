// Keyboard focus lives in the material. A focused tab
// brightens nothing behind its words (they keep 4.5:1 against every pixel
// focus changes round them), in all six lacquers by night and by day; a
// small control's focus stays inside its own face (nothing changes outside
// it, never a ring or a halo) and shows at 3:1 or more against its rest.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'law_support.dart';

void main() {
  setUpAll(loadLacquerFonts);
  tearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );

  for (final (p, b) in everyLacquer) {
    testWidgets(
      'a focused, chosen tab keeps its words 4.5:1 in $p by ${b.name}',
      (tester) async {
        window(tester, 600, 160);
        final theme = LacquerThemeData.preset(p, b);
        await tester.pumpWidget(
          host(
            theme,
            Center(
              child: LacquerTabBar<String>(
                tabs: const [
                  LacquerSegment(value: 'all', label: 'All'),
                  LacquerSegment(value: 'reading', label: 'Reading'),
                  LacquerSegment(value: 'wishlist', label: 'Wishlist'),
                ],
                value: 'reading',
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await settle(tester);
        final rest = await shoot(tester);
        await tab(tester);
        await settle(tester);
        final focused = await shoot(tester);
        final words = find.text('Reading');
        final ink = paragraphOf(tester, words).text.style!.color!;
        // Chosen: its words on the plaque.
        final plaque = rest.atOffset(
          rectOf(tester, words).bottomLeft + const Offset(-6, 4),
        );
        expect(
          contrast(ink, plaque),
          greaterThanOrEqualTo(4.5),
          reason: 'chosen words on the plaque',
        );
        // Focused and chosen: nothing that focus changes near the words stands
        // under 4.5:1 to them.
        var worst = double.infinity;
        for (final (x, y) in changed(
          rest,
          focused,
          rectOf(tester, words).inflate(3),
        )) {
          worst = math.min(worst, contrast(ink, focused.at(x, y)));
        }
        expect(
          worst,
          greaterThanOrEqualTo(4.5),
          reason: 'focused words against what focus changed round them',
        );
        // And focus shows.
        expect(
          changed(rest, focused).length,
          greaterThan(12),
          reason: 'focus shows',
        );
      },
    );
  }

  // A small control's face, by its own size, and what focus may change.
  final controls = <(String, Size, Widget Function(FocusNode))>[
    (
      'checkbox',
      const Size(22, 22),
      (n) => LacquerCheckbox(
        value: false,
        focusNode: n,
        semanticLabel: 'Done',
        onChanged: (_) {},
      ),
    ),
    (
      'checked box',
      const Size(22, 22),
      (n) => LacquerCheckbox(
        value: true,
        focusNode: n,
        semanticLabel: 'Done',
        onChanged: (_) {},
      ),
    ),
    (
      'radio',
      const Size(22, 22),
      (n) => LacquerRadio<int>(
        value: 1,
        groupValue: 1,
        focusNode: n,
        semanticLabel: 'One',
        onChanged: (_) {},
      ),
    ),
    (
      'switch',
      const Size(50, 28),
      (n) => LacquerSwitch(
        value: false,
        focusNode: n,
        semanticLabel: 'Remind',
        onChanged: (_) {},
      ),
    ),
    (
      'switch on',
      const Size(50, 28),
      (n) => LacquerSwitch(
        value: true,
        focusNode: n,
        semanticLabel: 'Remind',
        onChanged: (_) {},
      ),
    ),
    (
      'slider',
      const Size(24, 24),
      (n) => SizedBox(
        width: 240,
        child: LacquerSlider(
          value: 0.4,
          focusNode: n,
          semanticLabel: 'Size',
          onChanged: (_) {},
        ),
      ),
    ),
  ];

  for (final (p, b) in everyLacquer) {
    for (final (name, face, build) in controls) {
      testWidgets(
        'a focused $name keeps its focus in its face, 3:1, in $p by ${b.name}',
        (tester) async {
          window(tester, 400, 160);
          final node = FocusNode();
          addTearDown(node.dispose);
          final theme = LacquerThemeData.preset(p, b);
          await tester.pumpWidget(host(theme, Center(child: build(node))));
          await settle(tester);
          final rest = await shoot(tester);
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.alwaysTraditional;
          node.requestFocus();
          await settle(tester);
          final focused = await shoot(tester);
          final moved = changed(rest, focused);
          expect(moved, isNotEmpty, reason: 'focus shows');
          // Where focus changed anything: no wider or taller than the face.
          final xs = moved.map((m) => m.$1), ys = moved.map((m) => m.$2);
          final w = xs.reduce(math.max) - xs.reduce(math.min) + 1;
          final h = ys.reduce(math.max) - ys.reduce(math.min) + 1;
          expect(
            w,
            lessThanOrEqualTo(face.width + 2),
            reason: 'focus stays inside the face across',
          );
          expect(
            h,
            lessThanOrEqualTo(face.height + 2),
            reason: 'focus stays inside the face down',
          );
          // Enough of it at 3:1 against what was there.
          final strong = moved
              .where(
                (m) =>
                    contrast(rest.at(m.$1, m.$2), focused.at(m.$1, m.$2)) >= 3,
              )
              .length;
          expect(
            strong,
            greaterThanOrEqualTo(12),
            reason: 'focus at 3:1 over at least 12 px',
          );
        },
      );
    }
  }
}
