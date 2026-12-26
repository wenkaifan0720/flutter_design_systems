import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'scene.dart';

enum _Format { bold, italic, underline }

void main() {
  SceneBinding.instance;
  final it = find.byType(GlassToggleGroup<_Format>);
  late Set<_Format> values;
  late List<Set<_Format>> told;
  setUp(() {
    values = {_Format.bold};
    told = [];
  });

  Widget group({bool enabled = true, GlassAccent? accent, Color? color}) =>
      StatefulBuilder(
        builder: (context, set) => GlassToggleGroup<_Format>(
          values: values,
          semanticLabel: 'Format',
          semanticLabels: const {
            _Format.bold: 'Bold',
            _Format.italic: 'Italic',
            _Format.underline: 'Underline',
          },
          color: color,
          onChanged: !enabled
              ? null
              : (v) {
                  told.add(v);
                  set(() => values = v);
                },
          children: const {
            _Format.bold: Text('B'),
            _Format.italic: Text('I'),
            _Format.underline: Text('U'),
          },
        ),
      );
  // The middle of a place, from the start of the reading.
  Offset at(WidgetTester t, int i, {TextDirection way = TextDirection.ltr}) {
    final r = t.getRect(it), w = r.width / 3;
    final x = way == TextDirection.ltr ? w * (i + .5) : r.width - w * (i + .5);
    return r.topLeft + Offset(x, r.height / 2);
  }

  // The marks of the places that are on.
  List<Color> marks(WidgetTester t) => [
    for (final box
        in t
            .widgetList<DecoratedBox>(
              find.descendant(of: it, matching: find.byType(DecoratedBox)),
            )
            .skip(1))
      if (box.decoration case ShapeDecoration(:final color?) when color.a > .99)
        color,
  ];

  testWidgets('a tap turns one on or off, and several can be on', (t) async {
    await t.pumpWidget(stage(group()));
    await t.tapAt(at(t, 2));
    await t.pumpAndSettle();
    expect(values, {_Format.bold, _Format.underline});
    await t.tapAt(at(t, 0));
    await t.pumpAndSettle();
    expect(values, {_Format.underline});
    await t.tapAt(at(t, 2));
    await t.pumpAndSettle();
    expect(values, isEmpty);
    expect(told.length, 3);
  });

  testWidgets('held, a place dims, and it turns on only when let go', (
    t,
  ) async {
    await t.pumpWidget(stage(group()));
    final finger = await t.startGesture(at(t, 1));
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 500));
    expect(values, {_Format.bold}, reason: 'not before it is let go');
    final dim = [
      for (final o in t.widgetList<Opacity>(
        find.descendant(of: it, matching: find.byType(Opacity)),
      ))
        o.opacity,
    ];
    expect(dim.where((o) => o < .5), hasLength(1), reason: '$dim');
    await finger.up();
    await t.pumpAndSettle();
    expect(values, {_Format.bold, _Format.italic});
  });

  for (final way in TextDirection.values) {
    testWidgets('the arrows move along it and Space turns on, ${way.name}', (
      t,
    ) async {
      await t.pumpWidget(stage(group(), way: way));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(
        way == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft,
      );
      await t.pump();
      expect(values, {_Format.bold}, reason: 'an arrow only moves');
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(values, {_Format.bold, _Format.italic});
      await t.sendKeyEvent(LogicalKeyboardKey.end);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(values, {_Format.bold, _Format.italic, _Format.underline});
    });

    testWidgets('the places run in reading order, ${way.name}', (t) async {
      await t.pumpWidget(stage(group(), way: way));
      await t.tapAt(at(t, 2, way: way));
      await t.pumpAndSettle();
      expect(values, {_Format.bold, _Format.underline});
    });
  }

  testWidgets('the keyboard rings the place it is on, and only that one', (
    t,
  ) async {
    final rings = find.descendant(
      of: it,
      matching: find.byWidgetPredicate((w) => w is Ring && w.shown),
    );
    await t.pumpWidget(stage(group()));
    expect(rings, findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(rings, findsOneWidget);
    final first = t.getRect(rings);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    expect(rings, findsOneWidget);
    expect(t.getRect(rings).left, greaterThan(first.left));
  });

  testWidgets('a screen reader hears buttons that are selected or not', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await t.pumpWidget(stage(group()));
    expect(
      t.getSemantics(find.bySemanticsLabel('Bold')),
      matchesSemantics(
        label: 'Bold',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(
      t.getSemantics(find.bySemanticsLabel('Italic')),
      matchesSemantics(
        label: 'Italic',
        isButton: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    final node = t.getSemantics(find.bySemanticsLabel('Italic'));
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await t.pumpAndSettle();
    expect(values, {_Format.bold, _Format.italic});
    reader.dispose();
  });

  testWidgets('a finger has 32 points of height, a Mac 28', (t) async {
    final trough = find
        .descendant(of: it, matching: find.byType(DecoratedBox))
        .first;
    await t.pumpWidget(stage(group()));
    expect(t.getSize(trough).height, 32);
    expect(t.getSize(it).height, 40, reason: 'a finger reaches it');
    expect(t.getSize(trough).width, 3 * 44, reason: 'a place as wide as a key');
    await t.pumpWidget(stage(GlassSizes.desktop(child: group())));
    expect(t.getSize(trough).height, 28);
    expect(t.getSize(trough).width, greaterThanOrEqualTo(3 * 28));
  });

  // On a Mac's page: neighbours that are on lie on one shape with a line between them, and hairlines stand between those that are off.
  for (final dark in [false, true]) {
    for (final way in TextDirection.values) {
      testWidgets(
        "on a Mac's page it is a Mac's control, ${dark ? 'dark' : 'light'}, ${way.name}",
        (t) async {
          await ready(t);
          late Seen seen;
          Future<void> show(Set<_Format> on) async {
            values = on;
            await t.pumpWidget(
              stage(
                GlassSizes.desktop(child: group()),
                color: dark ? const Color(0xFF212121) : const Color(0xFFFFFFFF),
                brightness: dark ? Brightness.dark : Brightness.light,
                way: way,
              ),
            );
            seen = await see(t);
          }

          // Where the place at [i] ends and the next one starts, [down] from the upper edge, and beside it in its place.
          (List<int>, List<int>) end(int i, double down) {
            final box = t.getRect(it),
                x = box.width / 3 * (i + 1),
                at = way == TextDirection.ltr ? box.left + x : box.right - x,
                y = box.top + (box.height - 28) / 2 + down;
            return (
              seen.colour(Offset(at, y)),
              seen.colour(Offset(at + (way == TextDirection.ltr ? -3 : 3), y)),
            );
          }

          bool blue(List<int> colour) => colour[2] - colour[0] > 120;
          int light(List<int> colour) => colour.reduce((a, b) => a + b);
          await show({_Format.bold, _Format.italic});
          // At once: nothing fades.
          for (final down in [1.0, 14.0, 26.0]) {
            final (line, beside) = end(0, down);
            expect(blue(beside), isTrue, reason: 'joined up to the edge');
            expect(
              light(line) - light(beside),
              dark ? greaterThan(30) : lessThan(-30),
            );
          }
          // Round at its end, and no hairline beside it.
          expect(blue(end(1, 14).$2), isTrue);
          expect(blue(end(1, 1).$2), isFalse);
          expect(end(1, 14).$1, isNot(predicate<List<int>>(blue)));
          await show({});
          for (final i in [0, 1]) {
            final (line, beside) = end(i, 14);
            expect(blue(beside), isFalse);
            expect(
              light(line) - light(beside),
              dark ? greaterThan(60) : lessThan(-60),
            );
            expect(end(i, 2).$1, end(i, 2).$2, reason: 'it ends 5 before');
          }
          // None on either side of one that is on, where its end is round.
          final trough = end(0, 14).$2;
          await show({_Format.italic});
          for (final i in [0, 1]) {
            for (final (c, tone) in end(i, 6).$1.indexed) {
              expect(tone, closeTo(trough[c], 6));
            }
          }
          for (final word in ['B', 'I', 'U']) {
            expect(
              t
                  .widget<RichText>(find.text(word, findRichText: true))
                  .text
                  .style!
                  .fontWeight,
              FontWeight.w400,
            );
          }
        },
      );
    }
  }

  // Apple's on a Mac's page: 236 to 196 by day and 44 to 82 by night where it is off, a tenth darker or an eighth lighter where it is on.
  for (final dark in [false, true]) {
    for (final way in TextDirection.values) {
      testWidgets(
        "held on a Mac's page, a place has a shade of its own, ${dark ? 'dark' : 'light'}, ${way.name}",
        (t) async {
          await ready(t);
          final start = way == TextDirection.ltr ? 1.0 : -1.0;
          Offset place(int i) {
            final box = t.getRect(it);
            return box.center + Offset(start * (i - 1) * box.width / 3, 0);
          }

          // Beside the word of the place at [i], and where it ends and the next one starts, 6 below the upper edge.
          List<int> beside(Seen seen, int i) =>
              seen.colour(place(i) + const Offset(0, -11));
          List<int> end(Seen seen, int i) => seen.colour(
            place(i) + Offset(start * t.getSize(it).width / 6, -8),
          );
          values = {_Format.bold};
          await t.pumpWidget(
            stage(
              GlassSizes.desktop(child: group()),
              color: dark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF),
              brightness: dark ? Brightness.dark : Brightness.light,
              way: way,
            ),
          );
          final rest = await see(t);
          expect(end(rest, 1), isNot(beside(rest, 1)), reason: 'a hairline');
          for (final kind in [
            PointerDeviceKind.mouse,
            PointerDeviceKind.touch,
          ]) {
            values = {_Format.bold};
            await t.pumpAndSettle();
            // One that is off, beside one that is off and one that is on.
            var press = await t.startGesture(place(1), kind: kind);
            // A finger's press shows only once it can't be a scroll any more.
            await t.pump(const Duration(milliseconds: 150));
            await t.pump();
            for (final ms in [1, 400]) {
              final seen = await see(t, Duration(milliseconds: ms));
              expect(
                beside(seen, 1)[0] - beside(rest, 1)[0],
                dark ? inInclusiveRange(34, 40) : inInclusiveRange(-42, -38),
                reason: '$ms ms',
              );
              expect(beside(seen, 0), beside(rest, 0));
              expect(beside(seen, 2), beside(rest, 2));
              expect(end(seen, 1), isNot(end(rest, 1)), reason: 'no hairline');
            }
            await press.up();
            await t.pump();
            final on = await see(t, const Duration(milliseconds: 1));
            expect(values, {_Format.bold, _Format.italic});
            expect(beside(on, 1), beside(rest, 0), reason: 'on at once');
            // One that is on, joined to its neighbour.
            press = await t.startGesture(place(1), kind: kind);
            await t.pump(const Duration(milliseconds: 150));
            await t.pump();
            final held = await see(t, const Duration(milliseconds: 1));
            expect(
              beside(held, 1)[2] - beside(on, 1)[2],
              dark ? greaterThan(3) : lessThan(-18),
            );
            expect(beside(held, 0), beside(on, 0), reason: 'only its part');
            await press.up();
            await t.pumpAndSettle();
            final gone = await see(t);
            for (var i = 0; i < 3; i++) {
              expect(beside(gone, i), beside(rest, i));
              expect(end(gone, i), end(rest, i));
            }
          }
          expect(
            find.descendant(of: it, matching: find.byType(Opacity)),
            findsNothing,
            reason: 'the word stays as it is',
          );
        },
      );
    }
  }

  testWidgets('at twice the text it grows and keeps its words whole', (
    t,
  ) async {
    await t.pumpWidget(stage(group(), text: 2));
    expect(t.getSize(it).height, greaterThan(32));
    expectWordsWhole(t, it);
  });

  for (final (name, brightness, contrast) in [
    ('light', Brightness.light, false),
    ('dark', Brightness.dark, false),
    ('light, more contrast', Brightness.light, true),
    ('dark, more contrast', Brightness.dark, true),
  ]) {
    testWidgets('white words on one that is on read at 4.5:1, $name', (
      t,
    ) async {
      for (final accent in [
        GlassAccent.blue,
        GlassAccent.from(const Color(0xFF34C759)),
        GlassAccent.from(const Color(0xFFFFCC00)),
      ]) {
        await t.pumpWidget(
          stage(
            group(),
            brightness: brightness,
            contrast: contrast,
            accent: accent,
          ),
        );
        await t.pumpAndSettle();
        final on = marks(t);
        expect(on, hasLength(1));
        expect(
          RawPalette.contrastRatio(const Color(0xFFFFFFFF), on.single),
          greaterThanOrEqualTo(4.5),
          reason: '${accent.light} ${on.single}',
        );
      }
    });
  }

  testWidgets('off, it is faint and a tap does nothing', (t) async {
    await t.pumpWidget(stage(group(enabled: false)));
    await t.tapAt(at(t, 1));
    await t.pumpAndSettle();
    expect(values, {_Format.bold});
  });

  testWidgets('a pointer over a place changes nothing, and shows the hand', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(group()));
    final before = await see(t);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(at(t, 1));
    await t.pumpAndSettle();
    expect((await see(t)).changed(before), Rect.zero);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
  });

  // Apple's NSSegmentedControl: Bold 55.5, Italic 57, Underline 86.5 wide, 14 beside each word; given 120 more, each takes 40 of it.
  for (final way in TextDirection.values) {
    testWidgets(
      "on a Mac's page each place is as wide as its own words, ${way.name}",
      (t) async {
        await ready(t);
        const words = ['Go', 'Going', 'Underline'];
        var on = <int>{1};
        Future<List<Rect>> places({double? width, double text = 1}) async {
          await t.pumpWidget(
            stage(
              GlassSizes.desktop(
                child: SizedBox(
                  width: width,
                  child: StatefulBuilder(
                    builder: (context, set) => GlassToggleGroup<int>(
                      values: on,
                      onChanged: (now) => set(() => on = now),
                      children: {
                        for (final (i, word) in words.indexed) i: Text(word),
                      },
                    ),
                  ),
                ),
              ),
              way: way,
              text: text,
            ),
          );
          return [
            for (final ring in find.byType(Ring).evaluate())
              t.getRect(find.byWidget(ring.widget)),
          ];
        }

        List<double> wide(List<Rect> places) => [
          for (final place in places) place.width,
        ];
        // The test font's letters are as wide as they are high, 13.
        final own = [for (final word in words) 13.0 * word.length + 28];
        final rest = await places();
        expect(wide(rest), own);
        expect({for (final place in rest) place.height}, {28.0});
        for (final (a, b) in [(0, 1), (1, 2)]) {
          expect(
            way == TextDirection.ltr
                ? rest[b].left - rest[a].right
                : rest[a].left - rest[b].right,
            0,
          );
        }
        // More room is shared evenly.
        final sum = own.reduce((a, b) => a + b);
        expect(wide(await places(width: sum + 120)), [
          for (final w in own) w + 40,
        ]);
        // With less, all words get smaller alike, and keep what is beside them.
        final less = wide(await places(width: sum - 52));
        for (final (i, w) in less.indexed) {
          expect(w, closeTo((own[i] - 28) * .75 + 28, .01));
        }
        // Larger words make each place wider by as much as they are.
        expect(wide(await places(text: 1.5)), [
          for (final word in words) (19.5 * word.length).ceil() + 28,
        ]);
        // The colour lies under the whole of the place, and a press on its end is a press on it.
        final now = await places();
        final seen = await see(t);
        bool blue(double x) {
          final c = seen.colour(Offset(x, now[1].center.dy + 11));
          return c[2] - c[0] > 60;
        }

        expect(blue(now[1].left + 12), isTrue);
        expect(blue(now[1].right - 12), isTrue);
        expect(blue(now[1].left - 3), isFalse);
        expect(blue(now[1].right + 3), isFalse);
        await t.tapAt(
          Offset(
            way == TextDirection.ltr ? now[2].right - 6 : now[2].left + 6,
            now[2].center.dy,
          ),
        );
        await t.pumpAndSettle();
        expect(on, {1, 2});
      },
    );
  }
}
