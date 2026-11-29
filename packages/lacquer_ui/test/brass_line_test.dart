// Brass is the line. A destructive button's rim, inlay and
// focus lines are brass, never red; by day Remove does not look like Save
// (its own deeper fill), its words 4.5:1 on it.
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
      'destructive buttons are strung and focused in brass in $p by ${b.name}',
      (tester) async {
        window(tester, 600, 200);
        final theme = LacquerThemeData.preset(p, b);
        final text = FocusNode(), plain = FocusNode(), main = FocusNode();
        addTearDown(text.dispose);
        addTearDown(plain.dispose);
        addTearDown(main.dispose);
        await tester.pumpWidget(
          host(
            theme,
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LacquerButton.text(
                    key: const ValueKey('text'),
                    focusNode: text,
                    isDestructiveAction: true,
                    onPressed: () {},
                    child: const Text('Sign out'),
                  ),
                  const SizedBox(width: 16),
                  LacquerButton(
                    key: const ValueKey('plain'),
                    focusNode: plain,
                    isDestructiveAction: true,
                    onPressed: () {},
                    child: const Text('Remove'),
                  ),
                  const SizedBox(width: 16),
                  LacquerButton.primary(
                    key: const ValueKey('main'),
                    focusNode: main,
                    isDestructiveAction: true,
                    onPressed: () {},
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ),
          ),
        );
        await settle(tester);
        final rest = await shoot(tester);
        // Rims: the outermost column of each strung button, at its middle.
        for (final k in ['plain', 'main']) {
          final r = rectOf(tester, find.byKey(ValueKey(k)));
          final face = faceOf(tester, find.byKey(ValueKey(k)));
          final rim = rest.at(
            (face?.left ?? r.left).floor(),
            r.center.dy.floor(),
          );
          expect(isRed(rim), isFalse, reason: '$k: its rim is not red ($rim)');
        }
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        for (final (k, node) in [
          ('text', text),
          ('plain', plain),
          ('main', main),
        ]) {
          node.requestFocus();
          await settle(tester);
          final focused = await shoot(tester);
          final area = rectOf(tester, find.byKey(ValueKey(k)));
          final moved = changed(rest, focused, area);
          expect(moved, isNotEmpty, reason: '$k: focus shows');
          final red = moved
              .where(
                (m) =>
                    isRed(focused.at(m.$1, m.$2)) &&
                    !isRed(rest.at(m.$1, m.$2)),
              )
              .length;
          expect(red, 0, reason: '$k: focus brings no red');
          await settle(tester);
          FocusManager.instance.primaryFocus?.unfocus();
          await settle(tester);
        }
      },
    );

    if (b == Brightness.light) {
      testWidgets('by day Remove has its own fill in $p', (tester) async {
        window(tester, 600, 200);
        final theme = LacquerThemeData.preset(p, b);
        await tester.pumpWidget(
          host(
            theme,
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LacquerButton.primary(
                    key: const ValueKey('save'),
                    onPressed: () {},
                    child: const Text('Save'),
                  ),
                  const SizedBox(width: 16),
                  LacquerButton.primary(
                    key: const ValueKey('remove'),
                    isDestructiveAction: true,
                    onPressed: () {},
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ),
          ),
        );
        await settle(tester);
        final shot = await shoot(tester);
        Color fill(String k) {
          final r = rectOf(tester, find.byKey(ValueKey(k)));
          final face = faceOf(tester, find.byKey(ValueKey(k))) ?? r;
          return shot.at((face.left + 2).floor(), face.center.dy.floor());
        }

        final save = fill('save'), remove = fill('remove');
        expect(
          deltaE(save, remove),
          greaterThanOrEqualTo(12),
          reason: 'Remove ($remove) does not look like Save ($save)',
        );
        final words = paragraphOf(
          tester,
          find.text('REMOVE'),
        ).text.style!.color!;
        expect(
          contrast(words, remove),
          greaterThanOrEqualTo(4.5),
          reason: 'its words on its fill',
        );
      });
    }
  }
}
