import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/key_cap.dart' show shortcutSign;

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const commandK = SingleActivator(LogicalKeyboardKey.keyK, meta: true);
  // Each cap as drawn, where its sinking shows.
  List<Rect> caps(WidgetTester t) => [
    for (final e in find.byType(GlassKeyCap).evaluate())
      t.getRect(
        find
            .descendant(
              of: find.byElementPredicate((x) => x == e),
              matching: find.byType(CustomPaint),
            )
            .first,
      ),
  ];

  testWidgets(
    "on a Mac the keys are Apple's signs, drawn, then the letter; a screen reader hears their names",
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(
        stage(
          const GlassShortcut(
            activator: commandK,
            platform: TargetPlatform.macOS,
          ),
        ),
      );
      expect(find.byType(GlassKeyCap), findsNWidgets(2));
      expect(find.text('K'), findsOneWidget);
      expect(
        find.text('⌘'),
        findsNothing,
        reason: 'the sign is drawn, not set in a face that may lack it',
      );
      expect(find.bySemanticsLabel('Command K'), findsOneWidget);
      heard.dispose();
    },
  );

  testWidgets('elsewhere the keys are words, in the order of the platform', (
    t,
  ) async {
    await t.pumpWidget(
      stage(
        const GlassShortcut(
          activator: SingleActivator(
            LogicalKeyboardKey.keyW,
            control: true,
            shift: true,
          ),
          platform: TargetPlatform.windows,
        ),
      ),
    );
    final texts = [
      for (final e
          in find
              .descendant(
                of: find.byType(GlassKeyCap),
                matching: find.byType(Text),
              )
              .evaluate())
        (e.widget as Text).data,
    ];
    expect(texts, ['Ctrl', 'Shift', 'W']);
  });

  testWidgets(
    'caps grow with the text, and read left to right on a right-to-left page',
    (t) async {
      await t.pumpWidget(
        stage(
          const GlassShortcut(
            activator: commandK,
            platform: TargetPlatform.macOS,
          ),
        ),
      );
      expect(caps(t).first.height, moreOrLessEquals(13 * 1.7));
      await t.pumpWidget(
        stage(
          const GlassShortcut(
            activator: commandK,
            platform: TargetPlatform.macOS,
          ),
          text: 2,
          way: TextDirection.rtl,
        ),
      );
      final big = caps(t);
      expect(big.first.height, moreOrLessEquals(26 * 1.7));
      expect(big.first.left, lessThan(big.last.left), reason: '⌘ before K');
      expect(big.last.left - big.first.right, 3);
    },
  );

  testWidgets(
    'while the keys are held on a keyboard, the caps sink by a point',
    (t) async {
      await t.pumpWidget(
        stage(
          const GlassShortcut(
            activator: commandK,
            platform: TargetPlatform.macOS,
          ),
        ),
      );
      final up = caps(t);
      await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await t.pumpAndSettle();
      expect(caps(t), up, reason: 'not with one of them');
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyK);
      await t.pumpAndSettle();
      expect([for (final r in caps(t)) r.top - up.first.top], [1, 1]);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyK);
      await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await t.pumpAndSettle();
      expect(caps(t), up);
    },
  );

  testWidgets(
    'a cap is a faint fill with a darker lower edge, which goes while it is held',
    (t) async {
      await ready(t);
      Future<List<double>> look(bool held) async {
        await t.pumpWidget(
          stage(
            GlassKeyCap(held: held, child: const SizedBox(width: 30)),
            color: const Color(0xFFFFFFFF),
            text: 3,
          ),
        );
        await t.pumpAndSettle();
        final box = t.getRect(find.byType(GlassKeyCap).first),
            seen = await see(t);
        return [
          seen.at(box.center),
          seen.at(box.bottomCenter - const Offset(0, .5)),
        ];
      }

      final [middle, edge] = await look(false);
      expect(
        middle,
        inInclusiveRange(235, 250),
        reason: 'a faint fill: $middle',
      );
      expect(edge, lessThan(middle - 20), reason: 'a darker lower edge: $edge');
      final [heldMiddle, heldEdge] = await look(true);
      expect(heldMiddle, lessThan(middle), reason: 'a little darker held');
      expect((heldEdge - heldMiddle).abs(), lessThan(4), reason: 'and no edge');
    },
  );
  testWidgets(
    '⌘ is a square whose sides run on into four loops, each open towards the middle',
    (t) async {
      await ready(t, size: const Size(200, 200));
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Center(
              child: IconTheme(
                data: const IconThemeData(size: 100, color: Color(0xFF000000)),
                child: shortcutSign('⌘')!,
              ),
            ),
          ),
        ),
      );
      final seen = await see(t);
      const middle = Offset(100, 100);
      for (final way in const [
        Offset(1, -1),
        Offset(1, 1),
        Offset(-1, 1),
        Offset(-1, -1),
      ]) {
        // From the middle out along a diagonal: the square's corner, where two sides cross, then the far side of a loop; nothing between,
        // as the loop is open towards the middle.
        var strokes = 0, inked = false;
        for (var k = 0.0; k < 70; k += .5) {
          final ink = seen.at(middle + way * (k / 1.4142)) < 128;
          if (ink && !inked) strokes++;
          inked = ink;
        }
        expect(strokes, 2, reason: 'along ' + way.toString());
      }
      expect(seen.at(middle), greaterThan(200), reason: 'the square is open');
    },
  );
}
