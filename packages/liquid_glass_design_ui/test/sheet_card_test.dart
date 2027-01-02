import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:liquid_glass_design_ui/src/on_glass.dart' show OnSheet;

// A sheet on a screen wider than its card, as Apple's on an iPad (the keyboard's
// frame from its public notification: iPad Pro 11 inch simulator, iOS 27.2, 834 x 1210 points upright and 1210 x 834 on its side, a safe
// area of 24 points at the top, under the status bar, and 25 at the foot, keyboards 340 and 428 points high). Of one height it is that share of a room of 580 x 660 in the middle of
// the screen, at its lower end: medium is 370.5 points high. Of several it is a card as wide, standing on the safe area and reaching up to
// 32 points from the top at the full height, each height a share of that: medium is 646.5 of 1153 points upright. At the full height of
// its room it is opaque, 243, 244, 242 or 20, 25, 18 in the dark, with a wide shadow. A keyboard takes the room of one height into the
// middle of what it leaves, but no higher than 42 points; a card too high for what is left then fills it and turns opaque. One of several
// goes to its highest.
void main() {
  final keys = ValueNotifier<double>(0);
  setUp(() => keys.value = 0);
  const upright = Size(834, 1210), side = Size(1210, 834), medium = .561;
  final pane = find.byType(GlassPane);
  final fill = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Opaque',
  );
  final lifted = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Lifted',
  );

  Widget page(
    List<double>? heights,
    Size size, {
    bool dark = false,
    bool still = false,
    double top = 24,
    bool grouped = false,
    bool? solid,
  }) => ValueListenableBuilder<double>(
    valueListenable: keys,
    builder: (context, k, _) => MediaQuery(
      data: MediaQueryData(
        size: size,
        padding: EdgeInsets.only(top: top, bottom: math.max(25 - k, 0)),
        viewPadding: EdgeInsets.only(top: top, bottom: 25),
        viewInsets: EdgeInsets.only(bottom: k),
        platformBrightness: dark ? Brightness.dark : Brightness.light,
        disableAnimations: still,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          child: Overlay.wrap(
            child: GlassSheet(
              open: true,
              onOpenChanged: (_) {},
              heights: heights,
              grouped: grouped,
              opaque: solid,
              content: (context) => heights == null
                  ? const SizedBox(height: 300)
                  : const Column(
                      children: [
                        SizedBox(key: Key('top'), height: 30, width: 100),
                        Spacer(),
                        SizedBox(key: Key('foot'), height: 30, width: 100),
                      ],
                    ),
              child: const ColoredBox(
                color: Color(0xFF2E4A7A),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> show(
    WidgetTester t,
    List<double>? heights,
    Size size, {
    bool dark = false,
    bool still = false,
    double top = 24,
    bool grouped = false,
    bool? solid,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      page(
        heights,
        size,
        dark: dark,
        still: still,
        top: top,
        grouped: grouped,
        solid: solid,
      ),
    );
    await t.pumpAndSettle();
  }

  Rect card(WidgetTester t) => t.getRect(pane);

  // What a painter draws first, or null where it draws nothing.
  Paint? drawn(WidgetTester t, Finder painter, [Symbol how = #drawPath]) {
    Paint? seen;
    expect(
      t.renderObject(painter),
      paints..everything((method, args) {
        if (method == how) seen ??= args[1] as Paint;
        return true;
      }),
    );
    return seen;
  }

  double opaque(WidgetTester t) => drawn(t, fill)?.color.a ?? 0;
  int? color(WidgetTester t) =>
      drawn(t, fill)?.color.withValues(alpha: 1).toARGB32();

  void at(WidgetTester t, Rect apple, {double within = 1, String? reason}) {
    final r = card(t);
    for (final (name, ours, theirs) in [
      ('left', r.left, apple.left),
      ('top', r.top, apple.top),
      ('right', r.right, apple.right),
      ('bottom', r.bottom, apple.bottom),
    ]) {
      expect(
        ours,
        closeTo(theirs, within),
        reason: '${reason ?? ''} $name: $r against Apple\'s $apple',
      );
    }
  }

  Future<void> grab(WidgetTester t) async {
    await t.tap(find.bySemanticsLabel('Drag handle'));
    await t.pumpAndSettle();
  }

  // The keyboard comes or goes as iOS moves it, a frame at a time, critically damped at 24 a second; the opacity on each frame.
  Future<List<double>> move(WidgetTester t, double from, double to) async {
    final seen = <double>[];
    for (var i = 1; i <= 40; i++) {
      final s = i / 60 * 24;
      keys.value = to + (from - to) * (1 + s) * math.exp(-s);
      await t.pump(const Duration(microseconds: 16667));
      seen.add(opaque(t));
    }
    keys.value = to;
    await t.pumpAndSettle();
    return seen;
  }

  testWidgets(
    'one height: that share of a room of 580 x 660 in the middle of the screen, at its lower end; glass, no grabber',
    (t) async {
      for (final (size, apple) in [
        (upright, const Rect.fromLTRB(127, 565, 707, 935)),
        (side, const Rect.fromLTRB(315, 377, 895, 747)),
      ]) {
        await show(t, const [medium], size);
        at(t, apple, reason: '$size');
        expect(opaque(t), 0);
        expect(find.bySemanticsLabel('Drag handle'), findsNothing);
        await t.pumpWidget(const SizedBox());
      }
      await show(t, const [.3], upright);
      at(t, const Rect.fromLTRB(127, 737, 707, 935), reason: 'a .3 room');
    },
  );

  testWidgets(
    'one height of the whole room: opaque, 243, 244, 242 or 20, 25, 18 in the dark, with a wide shadow',
    (t) async {
      for (final dark in [false, true]) {
        await show(t, const [1], upright, dark: dark);
        at(t, const Rect.fromLTRB(127, 275, 707, 935));
        expect(opaque(t), 1);
        expect(color(t), dark ? 0xFF141912 : 0xFFF3F4F2);
        // A rounded box: another outline takes the renderer passes of their own to blur, in every frame.
        final shadow = drawn(t, lifted, #drawRRect)!;
        expect(shadow.color.a, closeTo(.08, .002));
        expect(shadow.maskFilter, const MaskFilter.blur(BlurStyle.normal, 34));
        // No rim and no shadow of glass beside it.
        expect(
          t.widget<GlassPane>(find.byType(GlassPane).first).share?.glass,
          0,
        );
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'under a grouped list a full card is the grouped page: 242, 242, 247 or 28, 28, 30 in the dark',
    (t) async {
      // The last colour laid over the sheet is what shows.
      int shown() {
        int? last;
        expect(
          t.renderObject(fill),
          paints..everything((method, args) {
            if (method == #drawPath && (args[1] as Paint).color.a == 1) {
              last = (args[1] as Paint).color.toARGB32();
            }
            return true;
          }),
        );
        return last!;
      }

      for (final dark in [false, true]) {
        for (final heights in const [
          [1.0],
          [medium, 1.0],
        ]) {
          await show(t, heights, upright, dark: dark, grouped: true);
          if (heights.length > 1) {
            expect(
              OnSheet.groundOf(t.element(find.byKey(const Key('top'))))?.x,
              0,
              reason: 'glass at its lower height',
            );
            await grab(t);
          }
          expect(
            shown(),
            dark ? 0xFF1C1C1E : 0xFFF2F2F7,
            reason: '$heights, dark $dark',
          );
          expect(
            OnSheet.groundOf(t.element(find.byKey(const Key('top'))))?.x,
            1,
            reason: 'what lies on it knows',
          );
          await t.pumpWidget(const SizedBox());
        }
      }
    },
  );

  testWidgets(
    'a keyboard that makes a card of a list fill its room turns it, and what lies on it, in the same way',
    (t) async {
      double ground() =>
          OnSheet.groundOf(t.element(find.byKey(const Key('top'))))!.x;
      await show(t, const [.9], side, grouped: true);
      expect((opaque(t), ground()), (0, 0));
      keys.value = 428;
      await t.pumpAndSettle();
      expect((opaque(t), ground()), (1, 1));
      keys.value = 0;
      await t.pumpAndSettle();
      expect((opaque(t), ground()), (0, 0));
    },
  );

  testWidgets(
    'several heights: a card as wide, standing on the safe area and reaching up to 32 points; each height a share of that',
    (t) async {
      await show(t, const [.3, medium, 1], upright);
      at(t, const Rect.fromLTRB(127, 838.5, 707, 1185));
      expect(find.bySemanticsLabel('Drag handle'), findsOneWidget);
      await grab(t);
      at(t, const Rect.fromLTRB(127, 539, 707, 1185), reason: 'medium');
      expect(opaque(t), 0);
      await grab(t);
      at(t, const Rect.fromLTRB(127, 32, 707, 1185), reason: 'the full height');
      expect(opaque(t), 1);
      expect(color(t), 0xFFF3F4F2);
      expect(
        t.widget<GlassPane>(pane).shape,
        const GlassShape.rounded(32),
        reason: 'as round as before, all four corners',
      );
      await t.pumpWidget(const SizedBox());

      await show(t, const [medium, .9], upright);
      await grab(t);
      at(t, const Rect.fromLTRB(127, 147, 707, 1185), reason: '.9');
      expect(opaque(t), 0, reason: 'short of the full height it stays glass');
      await t.pumpWidget(const SizedBox());

      await show(t, const [.3, medium, 1], side);
      at(t, const Rect.fromLTRB(315, 575.5, 895, 809), reason: 'on its side');
      await grab(t);
      at(
        t,
        const Rect.fromLTRB(315, 373.5, 895, 809),
        reason: 'medium on its side',
      );
      await grab(t);
      at(
        t,
        const Rect.fromLTRB(315, 32, 895, 809),
        reason: 'the full height on its side',
      );
    },
  );

  testWidgets(
    'several heights, in a window without a status bar: the full height reaches as far under the top, past the page bar\'s title',
    (t) async {
      await show(t, const [medium, 1], const Size(1440, 900), top: 0);
      await grab(t);
      expect(
        card(t).top,
        closeTo(8, .5),
        reason:
            '8 under the top, as 32 is under the iPad\'s 24 point status bar',
      );
    },
  );

  testWidgets(
    'a keyboard takes the room of one height into the middle of what it leaves, and the card goes along with it',
    (t) async {
      for (final (heights, apple) in [
        (const [.3], const Rect.fromLTRB(127, 567, 707, 765.5)),
        (const [medium], const Rect.fromLTRB(127, 395, 707, 765.5)),
        (const [.9], const Rect.fromLTRB(127, 171, 707, 765.5)),
        (const [1.0], const Rect.fromLTRB(127, 105, 707, 765)),
      ]) {
        await show(t, heights, upright);
        await move(t, 0, 340);
        at(t, apple, within: 1, reason: '$heights');
        expect(
          opaque(t),
          heights.first == 1 ? 1 : 0,
          reason: '$heights: it fits, as it was',
        );
        await t.pumpWidget(const SizedBox());
      }
      // On its way: Apple's foot where the keyboard's top was, four frames of a recording (the keyboard 7 points higher than it shows there).
      keys.value = 0;
      await show(t, const [medium], upright);
      for (final (keyboard, foot) in [
        (1080.0, 871.0),
        (999.0, 830.0),
        (943.0, 803.0),
        (910.0, 786.0),
      ]) {
        keys.value = 1210 - keyboard;
        await t.pump();
        expect(
          card(t).bottom,
          closeTo(foot, 1.6),
          reason: 'the keyboard at $keyboard',
        );
      }
    },
  );

  testWidgets(
    'on its side a keyboard leaves too little: a card too high fills what is left from 42 points to the keyboard, opaque',
    (t) async {
      for (final (heights, apple, shown) in [
        (const [.3], const Rect.fromLTRB(315, 208, 895, 406), 0.0),
        (const [medium], const Rect.fromLTRB(315, 42, 895, 406), 1.0),
        (const [.9], const Rect.fromLTRB(315, 42, 895, 406), 1.0),
      ]) {
        await show(t, heights, side);
        await move(t, 0, 428);
        at(t, apple, reason: '$heights');
        expect(opaque(t), shown, reason: '$heights');
        await move(t, 428, 0);
        expect(opaque(t), 0, reason: '$heights: glass again');
        await t.pumpWidget(const SizedBox());
      }
      await show(t, const [medium], side);
      at(
        t,
        const Rect.fromLTRB(315, 377, 895, 747),
        reason: 'back where it was',
      );
    },
  );

  testWidgets(
    'squeezed, it turns opaque on its own spring and back again; at once when nothing may move',
    (t) async {
      await show(t, const [medium], side);
      final coming = await move(t, 0, 428);
      final first = coming.indexWhere((o) => o > 0);
      expect(first, greaterThan(0));
      // The sheet's own spring, critically damped at 18.3 a second: a share of the way 3, 6 and 10 frames on.
      double spring(int frames) =>
          1 - (1 + 18.27 * frames / 60) * math.exp(-18.27 * frames / 60);
      for (final n in [3, 6, 10]) {
        expect(
          coming[first - 1 + n],
          closeTo(spring(n), .03),
          reason: 'frame $n',
        );
      }
      final going = await move(t, 428, 0);
      expect(
        going[1],
        lessThan(1),
        reason: 'it sets off as soon as it no longer fills its room, a frame later than Apple\'s',
      );
      expect(going.last, 0);
      await t.pumpWidget(const SizedBox());

      await show(t, const [medium], side, still: true);
      keys.value = 428;
      await t.pump();
      expect(opaque(t), 1);
    },
  );

  testWidgets(
    'several heights: a keyboard takes it to its highest, opaque, its content ending at the keyboard; then back',
    (t) async {
      for (final (size, keyboard, glass) in [
        (upright, 340.0, 539.0),
        (side, 428.0, 373.5),
      ]) {
        await show(t, const [medium, 1], size);
        await move(t, 0, keyboard);
        expect(card(t).top, closeTo(32, .5), reason: '$size');
        expect(opaque(t), 1);
        expect(
          t.getRect(find.byKey(const Key('foot'))).bottom,
          closeTo(size.height - keyboard, .5),
          reason: '$size: Apple\'s content ends there',
        );
        await move(t, keyboard, 0);
        expect(card(t).top, closeTo(glass, 1), reason: '$size');
        expect(opaque(t), 0);
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'without heights a card is as high as its content, at the lower end of its room, and opaque from its first frame',
    (t) async {
      for (final dark in [false, true]) {
        await t.pumpWidget(const SizedBox());
        t.view
          ..physicalSize = upright
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(page(null, upright, dark: dark));
        await t.pump();
        for (var i = 0; i < 10; i++) {
          await t.pump(const Duration(milliseconds: 16));
          expect(opaque(t), 1);
        }
        await t.pumpAndSettle();
        at(t, const Rect.fromLTRB(127, 635, 707, 935), within: .01);
        expect(color(t), dark ? 0xFF141912 : 0xFFF3F4F2);
        expect(drawn(t, lifted, #drawRRect), isNotNull);
      }
    },
  );

  testWidgets(
    'an app can have glass there, and an opaque one at any height; along the foot of a phone it is glass',
    (t) async {
      const phone = Size(402, 874);
      for (final (heights, size, solid, want) in [
        (null, upright, false, 0.0),
        (null, upright, true, 1.0),
        (const [medium], upright, true, 1.0),
        (const [medium, 1.0], upright, true, 1.0),
        (const [1.0], upright, false, 0.0),
        (null, phone, null, 0.0),
        (null, phone, true, 1.0),
        (const [medium, 1.0], phone, true, 1.0),
      ]) {
        await t.pumpWidget(const SizedBox());
        await show(t, heights, size, solid: solid);
        expect(opaque(t), want, reason: '$heights on $size, $solid');
        // Told otherwise while it is there, it turns at once.
        await show(t, heights, size, solid: !(want == 1));
        expect(opaque(t), 1 - want, reason: '$heights on $size, turned');
      }
    },
  );

  testWidgets('what lies on it knows that it is opaque', (t) async {
    for (final solid in [null, false]) {
      await t.pumpWidget(const SizedBox());
      await show(t, null, upright, grouped: true, solid: solid);
      final inside = t.element(
        find.descendant(
          of: pane,
          matching: find.byWidgetPredicate(
            (w) => w is SizedBox && w.height == 300,
          ),
        ),
      );
      expect(OnSheet.opaqueOf(inside), solid == null);
    }
  });

  // An iPhone 17 Pro on its side (iOS 27.2, 874 by 402 points): whatever its detents, the sheet covers the screen, opaque, with no grabber and
  // no corners, its bar's buttons 24 under the top.
  group('on a phone on its side', () {
    const phone = Size(402, 874), low = Size(874, 402);

    for (final heights in <List<double>?>[
      const [.62, 1],
      const [.5],
      null,
    ]) {
      testWidgets('it covers the screen, with heights of $heights', (t) async {
        await show(t, heights, low, top: 0, grouped: true);
        expect(card(t), Offset.zero & low);
        expect(opaque(t), 1);
        expect(t.widget<GlassPane>(pane).shape, const GlassShape.rounded(0));
        expect(find.bySemanticsLabel('Drag handle'), findsNothing);
        expect(lifted, findsNothing);
        if (heights != null) {
          expect(t.getTopLeft(find.byKey(const Key('top'))).dy, 10);
        }
        // A keyboard leaves the content the room above it.
        keys.value = 200;
        await t.pumpAndSettle();
        expect(card(t), Offset.zero & low);
        if (heights != null) {
          expect(t.getBottomLeft(find.byKey(const Key('foot'))).dy, 202);
        }
      });
    }

    testWidgets('turned back it is where it was, its content untouched', (
      t,
    ) async {
      await show(t, const [.5, 1], phone, top: 62);
      final before = card(t), content = t.element(find.byKey(const Key('top')));
      expect(opaque(t), 0);
      await show(t, const [.5, 1], low, top: 0);
      expect(card(t), Offset.zero & low);
      expect(opaque(t), 1);
      expect(t.element(find.byKey(const Key('top'))), same(content));
      await show(t, const [.5, 1], phone, top: 62);
      expect(card(t), before);
      expect(opaque(t), 0);
      expect(t.element(find.byKey(const Key('top'))), same(content));
    });

    testWidgets('one as high as its content is glass again, turned back', (
      t,
    ) async {
      await show(t, null, phone, top: 62);
      final before = card(t);
      await show(t, null, low, top: 0);
      expect(opaque(t), 1);
      await show(t, null, phone, top: 62);
      expect(card(t), before);
      expect(opaque(t), 0);
    });
  });
}
