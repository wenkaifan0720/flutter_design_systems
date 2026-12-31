// What the audit of 5.0.0 found missing: a pointer on every part (a face's
// step, a link's words, a page's dot, a day's bead, a slider's knob), a press
// on a page's dot, and the keyboard on a slider, a colour's thumbs, a row's
// grip and a code's box.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  // A desktop, where a pointer's highlights show from the first frame.
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      FrostedApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: Align(child: child)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What [part] draws under a resting pointer, then under a press held on
/// it, that it did not draw before, and the press past the pointer.
///
/// The pointer rests on [at] when the part answers in one of its words.
Future<(PaintChange, PaintChange, PaintChange)> _touched(
  WidgetTester tester,
  Finder part, {
  Finder? at,
}) async {
  final where = tester.getCenter(at ?? part);
  final rest = await paintOf(tester, part);
  final pointer = await mouse(tester);
  await pointer.moveTo(where);
  await tester.pumpAndSettle();
  final under = await paintOf(tester, part);
  await pointer.down(where);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final held = await paintOf(tester, part);
  // Away before letting go: nothing is chosen.
  await pointer.moveTo(const Offset(690, 690));
  await pointer.up();
  await tester.pumpAndSettle();
  return (under.since(rest), held.since(rest), held.since(under));
}

/// The knobs on the stage, as they are drawn: the round faces 22 across.
List<Rect> _knobs(WidgetTester tester) => [
  for (final e in find.byType(FrostedGlass).evaluate())
    if (e.size == const Size.square(22))
      tester.getRect(find.byWidget(e.widget)),
];

/// The parts with a face that showed nothing under a pointer.
final _faces = <String, (Widget Function(), Finder Function())>{
  'the main button': (
    () => FrostedButton(onPressed: () {}, child: const Text('Save draft')),
    () => find.byType(FrostedButton),
  ),
  'a glass button': (
    () => FrostedButton.glass(onPressed: () {}, child: const Text('Cancel')),
    () => find.byType(FrostedButton),
  ),
  'an icon button': (
    () => FrostedIconButton(
      const Icon(FrostedGlyphs.more),
      semanticLabel: 'More',
      onPressed: () {},
    ),
    () => find.byType(FrostedIconButton),
  ),
  'a checkbox': (
    () => FrostedCheckbox(
      value: false,
      semanticLabel: 'Water',
      onChanged: (_) {},
    ),
    () => find.byType(FrostedCheckbox),
  ),
  'a switch': (
    () =>
        FrostedSwitch(value: false, semanticLabel: 'Wi-Fi', onChanged: (_) {}),
    () => find.byType(FrostedSwitch),
  ),
  'a chip': (
    () => FrostedChip(const Text('Warm'), onPressed: () {}),
    () => find.byType(FrostedChip),
  ),
  'a text field': (
    () => const FrostedTextField(labelText: 'Title'),
    () => find.byType(FrostedGlass).first,
  ),
  'a search field': (
    () => FrostedSearchField(hintText: 'Search titles', onChanged: (_) {}),
    () => find.byType(FrostedSearchField),
  ),
  "a code's boxes": (
    () => FrostedInputOtp(labelText: 'Code', length: 4, onChanged: (_) {}),
    () => find.byType(FrostedGlass).last,
  ),
};

Widget _link() =>
    FrostedLink('Read the terms', link: 'terms', onPressed: () {});

Widget _dots() => FrostedPageDots(
  pageCount: 3,
  selectedIndex: 0,
  semanticLabel: 'Welcome',
  onChanged: (_) {},
);

Widget _month() => FrostedDatePicker(
  value: DateTime(2026, 11, 12),
  firstDate: DateTime(2026, 11),
  lastDate: DateTime(2026, 12, 31),
  currentDate: DateTime(2026, 11, 20),
  onChanged: (_) {},
);

Widget _slider() => FrostedSlider(
  value: 40,
  max: 100,
  divisions: 20,
  semanticLabel: 'Volume',
  onChanged: (_) {},
);

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness == Brightness.light ? 'by day' : 'by night';
    group(by, () {
      for (final MapEntry(key: name, value: (build, find)) in _faces.entries) {
        testWidgets('$name steps under a pointer', (tester) async {
          await _show(tester, build(), brightness: brightness);
          final (under, _, _) = await _touched(tester, find());
          expect(under.missing, isFalse, reason: '$under');
          // The face takes the step, not a line round it.
          expect(
            under.over8,
            greaterThan(.08 * under.pixels),
            reason: '$under',
          );
        });
      }

      testWidgets("a link's words answer a pointer, no plate behind them", (
        tester,
      ) async {
        await _show(tester, _link(), brightness: brightness);
        final (under, _, _) = await _touched(
          tester,
          find.byType(FrostedLink),
          at: find.textContaining('terms'),
        );
        expect(under.missing, isFalse, reason: '$under');
        expect(under.over8, lessThan(.35 * under.pixels), reason: '$under');
      });

      testWidgets("a trail's link answers a pointer in its word", (
        tester,
      ) async {
        await _show(
          tester,
          FrostedBreadcrumb(
            items: [
              FrostedBreadcrumbItem(const Text('Files'), onPressed: () {}),
              const FrostedBreadcrumbItem(Text('Notes')),
            ],
          ),
          brightness: brightness,
        );
        final (under, _, _) = await _touched(
          tester,
          find.byType(FrostedBreadcrumb),
          at: find.text('Files'),
        );
        expect(under.missing, isFalse, reason: '$under');
        expect(under.over8, lessThan(.35 * under.pixels), reason: '$under');
      });

      testWidgets("a page's dot swells under a pointer and sinks under a "
          'press', (tester) async {
        await _show(tester, _dots(), brightness: brightness);
        final dot = find.bySemanticsLabel(RegExp('2')).first;
        final (under, held, past) = await _touched(tester, dot);
        expect(under.missing, isFalse, reason: 'pointer $under');
        expect(held.missing, isFalse, reason: 'press $held');
        expect(past.missing, isFalse, reason: 'press past the pointer $past');
        // The dot itself, no plate behind it.
        expect(under.over8, lessThan(.2 * under.pixels), reason: '$under');
      });

      testWidgets("a day's bead takes the pointer, not its cell", (
        tester,
      ) async {
        await _show(tester, _month(), brightness: brightness);
        final day = find.bySemanticsLabel(RegExp('November 18')).first;
        final cell = tester.getRect(day);
        final rest = await paintOf(tester, day, around: 0);
        final pointer = await mouse(tester);
        await pointer.moveTo(cell.center);
        await tester.pumpAndSettle();
        final under = await paintOf(tester, day, around: 0);
        final change = under.since(rest);
        expect(change.missing, isFalse, reason: '$change');
        // The cell's corners, outside the bead, stay as they were.
        for (final (x, y) in [(1, 1), (under.width - 2, under.height - 2)]) {
          final i = (y * under.width + x) * 4;
          expect(
            under.rgba.sublist(i, i + 3),
            rest.rgba.sublist(i, i + 3),
            reason: 'the cell at $x,$y',
          );
        }
      });

      testWidgets("a slider's knob swells under a pointer and with the keys", (
        tester,
      ) async {
        await _show(tester, _slider(), brightness: brightness);
        final rest = _knobs(tester).single;
        final pointer = await mouse(tester);
        await pointer.moveTo(rest.center);
        await tester.pumpAndSettle();
        final under = _knobs(tester).single;
        await pointer.moveTo(const Offset(690, 690));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = _knobs(tester).single;
        expect(under.width, greaterThan(rest.width + 1));
        expect(keyed.width, greaterThan(under.width + 1));
      });

      testWidgets("a range's knob swells with the keys", (tester) async {
        await _show(
          tester,
          FrostedRangeSlider(
            values: const RawRangeValues(20, 60),
            max: 100,
            startLabel: 'Least',
            endLabel: 'Most',
            onChanged: (_) {},
          ),
          brightness: brightness,
        );
        final rest = _knobs(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = _knobs(tester);
        expect(keyed.first.width, greaterThan(rest.first.width + 3));
        expect(keyed.last.width, rest.last.width);
      });

      testWidgets("a colour's thumbs swell with the keys", (tester) async {
        await _show(
          tester,
          FrostedColorPicker(value: const Color(0xff32628c), onChanged: (_) {}),
          brightness: brightness,
        );
        final rest = _knobs(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final area = _knobs(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final hue = _knobs(tester);
        expect(area.first.width, greaterThan(rest.first.width + 3));
        expect(hue[1].width, greaterThan(rest[1].width + 3));
      });

      testWidgets("a row's grip shows the keys", (tester) async {
        await _show(
          tester,
          SizedBox(
            height: 200,
            child: FrostedReorderableListView<String>(
              items: const ['Park', 'Market'],
              labelOf: (stop) => stop,
              shrinkWrap: true,
              onReorder: (from, to) {},
              itemBuilder: (context, stop) =>
                  FrostedListTile(title: Text(stop), onPressed: () {}),
            ),
          ),
          brightness: brightness,
        );
        final grip = find
            .byWidgetPredicate(
              (w) => w is Semantics && w.properties.label == 'Reorder',
            )
            .first;
        final rest = await paintOf(tester, grip);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = (await paintOf(tester, grip)).since(rest);
        expect(keyed.missing, isFalse, reason: '$keyed');
      });

      testWidgets("a code's box lights its rim with the keys", (tester) async {
        // Shadows as an app draws them (flutter_test draws them solid): by
        // day the keyboard's part also lifts on a close, faint one.
        debugDisableShadows = false;
        await _show(
          tester,
          FrostedInputOtp(labelText: 'Code', length: 4, onChanged: (_) {}),
          brightness: brightness,
        );
        final box = find.byType(FrostedGlass).first;
        final rest = await paintOf(tester, box);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final keyed = await paintOf(tester, box);
        // More than its caret, which stands in the middle third: the rim
        // and, by day, the lift under it, quiet as the look's focus is.
        var moved = 0;
        for (var y = 0; y < keyed.height; y++) {
          for (var x = 0; x < keyed.width; x++) {
            if (x > keyed.width ~/ 3 && x < 2 * keyed.width ~/ 3) continue;
            final i = (y * keyed.width + x) * 4;
            for (var k = 0; k < 3; k++) {
              if ((keyed.rgba[i + k] - rest.rgba[i + k]).abs() > 3) {
                moved++;
                break;
              }
            }
          }
        }
        debugDisableShadows = true;
        expect(moved, greaterThan(.02 * keyed.width * keyed.height));
      });
    });
  }

  testWidgets('white glass under a pointer takes no dark edge', (tester) async {
    await _show(
      tester,
      FrostedButton.glass(onPressed: () {}, child: const SizedBox(width: 60)),
    );
    final (under, _, _) = await _touched(tester, find.byType(FrostedButton));
    expect(under.missing, isFalse, reason: '$under');
    // A step of the face and no more: a grey line round it moved 58 of 255.
    expect(under.most, lessThan(32), reason: '$under');
  });

  testWidgets('a faint dark rim lit catches a little more light, never a '
      'grey line', (tester) async {
    const rim = Color(0x14000000);
    for (final brightness in Brightness.values) {
      await _show(tester, const SizedBox(), brightness: brightness);
      final t = FrostedTheme.of(tester.element(find.byType(SizedBox).last));
      final day = brightness == Brightness.light;
      expect(frostedRimLight(t, rim, 0), rim);
      // Lit, it is white a little stronger than the rim at rest (0.4 more by
      // day, 0.3 by night), never a hard white line.
      final full = frostedRimLight(t, rim, 1);
      expect(full.withValues(alpha: 1), const Color(0xFFFFFFFF));
      expect(full.a, closeTo(rim.a + (day ? .4 : .3), 1e-3));
      // Half lit, mixed as light is (by how much of each is there): mostly
      // the light's white, not a grey half way from the rim's dark.
      final half = frostedRimLight(t, rim, .5);
      expect(half.withValues(alpha: 1).computeLuminance(), greaterThan(.6));
      expect(half.a, closeTo((rim.a + full.a) / 2, 1e-3));
      if (!day) {
        // By night the light is held under .55: a rim already that bright
        // keeps its own strength.
        const bright = Color(0x99FFFFFF);
        expect(frostedRimLight(t, bright, 1).a, closeTo(bright.a, 1e-3));
      }
    }
  });

  testWidgets('a slider says it takes the focus, and takes it from its node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _show(tester, _slider());
    final node = tester.getSemantics(find.byType(FrostedSlider));
    expect(node.flagsCollection.isFocused, isNot(Tristate.none));
    expect(node.getSemanticsData().hasAction(SemanticsAction.focus), isTrue);
    tester.platformDispatcher.onSemanticsActionEvent!(
      SemanticsActionEvent(
        type: SemanticsAction.focus,
        nodeId: node.id,
        viewId: tester.view.viewId,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(FrostedSlider)).flagsCollection.isFocused,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  for (final brightness in Brightness.values) {
    testWidgets('right to left, glass steps under a pointer '
        '(${brightness.name})', (tester) async {
      await _show(
        tester,
        FrostedButton.glass(
          onPressed: () {},
          icon: const Icon(FrostedGlyphs.more),
          child: const Text('إلغاء'),
        ),
        brightness: brightness,
        direction: TextDirection.rtl,
      );
      final (under, held, _) = await _touched(
        tester,
        find.byType(FrostedButton),
      );
      expect(under.missing, isFalse, reason: 'pointer $under');
      expect(held.missing, isFalse, reason: 'press $held');
    });
  }
}
