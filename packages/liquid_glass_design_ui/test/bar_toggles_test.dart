import 'dart:ui' show CheckedState;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/bar.dart' show OnSharedGlass;
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'scene.dart';

const _names = ['Bold', 'Italic', 'Underline'];

// A square sign of 12 in the colour of the icons.
class _Sign extends StatelessWidget {
  const _Sign();

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    child: ColoredBox(
      color: IconTheme.of(context).color!,
      child: const SizedBox.square(dimension: 12),
    ),
  );
}

// Toggles in a bar, and a bar's own button that turns something on: discs of the accent on the bar's glass.
void main() {
  SceneBinding.instance;
  final it = find.byType(GlassToggleGroup<int>);
  late Set<int> values;
  setUp(() => values = {});

  GlassToggleGroup<int> toggles(
    StateSetter? set, {
    Set<int>? on,
    bool words = false,
    int count = 3,
    Color? track,
  }) => GlassToggleGroup<int>(
    values: on ?? values,
    semanticLabel: 'Format',
    semanticLabels: {for (var i = 0; i < count; i++) i: _name(i)},
    trackColor: track,
    onChanged: set == null ? null : (v) => set(() => values = v),
    children: {
      for (var i = 0; i < count; i++) i: words ? Text(_name(i)) : const _Sign(),
    },
  );
  Widget group({
    Set<int>? on,
    bool enabled = true,
    bool words = false,
    Color? track,
  }) => StatefulBuilder(
    builder: (context, set) =>
        toggles(enabled ? set : null, on: on, words: words, track: track),
  );
  GlassButtonGroup lone({required bool on}) => GlassButtonGroup(
    items: [
      GlassBarItem(
        icon: const _Sign(),
        semanticLabel: 'Filter',
        selected: on,
        onPressed: () {},
      ),
    ],
  );
  Widget top(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: GlassNavigationBar(trailing: [child]),
  );
  Widget foot(Widget child) => Align(
    alignment: Alignment.bottomCenter,
    child: GlassToolbar(children: [child]),
  );
  Future<void> show(
    WidgetTester t,
    Widget bar, {
    bool dark = false,
    bool mac = false,
    bool contrast = false,
    bool still = false,
    TextDirection way = TextDirection.ltr,
    double text = 1,
    Color? page,
    GlassAccent? accent,
  }) async {
    final sized = mac ? GlassSizes.desktop(child: bar) : bar;
    await t.pumpWidget(
      stage(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: still),
            child: sized,
          ),
        ),
        color:
            page ?? (dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF)),
        brightness: dark ? Brightness.dark : Brightness.light,
        accent: accent,
        contrast: contrast,
        way: way,
        text: text,
      ),
    );
  }

  Rect sign(WidgetTester t, int i) => t.getRect(find.byType(_Sign).at(i));
  Color colour(Seen seen, Offset at) {
    final [r, g, b] = seen.colour(at);
    return Color.fromARGB(255, r, g, b);
  }

  // The disc beside the sign of the button at [i], and the sign.
  (Color, Color) seenAt(WidgetTester t, Seen seen, int i) {
    final middle = sign(t, i).center;
    return (colour(seen, middle - const Offset(11, 0)), colour(seen, middle));
  }

  for (final dark in [false, true]) {
    final light = dark ? 'dark' : 'light';
    for (final (name, bar, mac, pane, disc) in [
      ('in the top bar', top, false, 44.0, 36.0),
      ('in a toolbar', foot, false, 48.0, 38.0),
      ("in a Mac's bar", top, true, 36.0, 28.0),
    ]) {
      testWidgets('one that is on lies on a disc of its own $name, $light', (
        t,
      ) async {
        await ready(t);
        for (final i in [0, 1, 2]) {
          await show(
            t,
            bar(group(on: const {})),
            dark: dark,
            mac: mac,
          );
          await t.pumpAndSettle();
          final glass = t.getRect(find.byType(GlassButtonGroup).first),
              before = await see(t);
          await show(
            t,
            bar(group(on: {i})),
            dark: dark,
            mac: mac,
          );
          await t.pumpAndSettle();
          final mark = (await see(t)).changed(before, by: 24);
          expect(glass.height, pane);
          expect(mark.size, Size.square(disc));
          expect(mark.center, sign(t, i).center);
          expect(
            mark.left - glass.left,
            (pane - disc) / 2 + i * (mac ? 36 : 52),
          );
        }
      });
    }

    testWidgets('its colours, $light', (t) async {
      await ready(t);
      for (final (mac, contrast) in [
        (false, false),
        (false, true),
        (true, false),
        (true, true),
      ]) {
        for (final bar in [
          top(group(on: const {0})),
          top(lone(on: true)),
        ]) {
          await show(t, bar, dark: dark, mac: mac, contrast: contrast);
          await t.pumpAndSettle();
          final (disc, ink) = seenAt(t, await see(t), 0);
          final accent = switch ((dark, contrast)) {
            // On an iPhone a little of the glass's light lies on it in the dark.
            (true, false) when !mac => const Color(0xFF13A4FF),
            (true, true) when !mac => const Color(0xFF6FCBFF),
            (_, false) when mac => const Color(0xFF007AFF),
            (true, false) => GlassAccent.blue.dark,
            (false, false) => GlassAccent.blue.light,
            // White words with more contrast want light mode's, on a Mac in the dark too.
            (_, true) => GlassAccent.blue.highContrastLight,
          };
          expect(
            disc,
            isSameColorAs(accent, threshold: dark && !mac ? .03 : .01),
          );
          expect(
            ink,
            isSameColorAs(
              dark && !mac ? const Color(0xFF202020) : const Color(0xFFFFFFFF),
              threshold: .01,
            ),
          );
          expect(
            RawPalette.contrastRatio(disc, ink),
            greaterThan(contrast ? 4.5 : 3),
          );
        }
      }
    });
  }

  testWidgets('the glass shines through its disc, as through Apple\'s', (
    t,
  ) async {
    await ready(t);
    const orange = 0xFFFF8D28,
        green = 0xFF34C759,
        sea = 0xFF40A0C0,
        brown = 0xFF806040;
    for (final (dark, page, tint, apple) in [
      (false, 0xFFFFFFFF, null, 0xFF0087FE),
      (false, 0xFF999999, null, 0xFF007BEE),
      (false, 0xFFFFFFFF, orange, 0xFFFE8C27),
      (false, 0xFFFFFFFF, green, 0xFF33C658),
      (false, 0xFFFFFFFF, brown, 0xFF7F5F3F),
      (false, 0xFF999999, brown, 0xFF6B4C2D),
      (false, 0xFF404040, brown, 0xFF593B1C),
      (true, 0xFF000000, null, 0xFF13A4FF),
      (true, 0xFF404040, null, 0xFF35C6FF),
      (true, 0xFF000000, orange, 0xFFFFA13C),
      (true, 0xFF000000, green, 0xFF4DE072),
      (true, 0xFF000000, sea, 0xFF56B6D6),
      (true, 0xFF000000, brown, 0xFF9C7C5C),
      (true, 0xFF404040, brown, 0xFFCDAD8D),
      (true, 0xFF999999, brown, 0xFFFFE0C0),
    ]) {
      await show(
        t,
        foot(group(on: const {0})),
        dark: dark,
        page: Color(page),
        accent: tint == null
            ? null
            : GlassAccent(
                light: Color(tint),
                dark: Color(tint),
                highContrastLight: Color(tint),
                highContrastDark: Color(tint),
              ),
      );
      await t.pumpAndSettle();
      final (disc, _) = seenAt(t, await see(t), 0);
      expect(disc, isSameColorAs(Color(apple), threshold: 16 / 255));
    }
  });

  testWidgets('its sign stays on it while its glass comes', (t) async {
    await ready(t);
    for (final dark in [false, true]) {
      Future<void> bar({required bool shown}) => show(
        t,
        Center(
          child: GlassGroup(
            child: Glass(
              shown: shown,
              child: OnSharedGlass(child: lone(on: true)),
            ),
          ),
        ),
        dark: dark,
      );
      await t.pumpWidget(const SizedBox());
      await bar(shown: false);
      await t.pumpAndSettle();
      await bar(shown: true);
      for (var i = 0; i < 12; i++) {
        final (disc, ink) = seenAt(
          t,
          await see(t, const Duration(milliseconds: 33)),
          0,
        );
        if (i >= 3) {
          expect(
            ink.computeLuminance() - disc.computeLuminance(),
            dark ? lessThan(-.02) : greaterThan(.15),
            reason: '${33 * i} ms',
          );
        }
      }
    }
  });

  testWidgets('it is on at once and fades where it stands, on a Mac at once', (
    t,
  ) async {
    await ready(t);
    for (final (mac, still) in [(false, false), (true, false), (false, true)]) {
      Future<double> next(int ms) async =>
          seenAt(t, await see(t, Duration(milliseconds: ms)), 1).$1.r;
      Future<void> turn({required bool on}) => show(
        t,
        foot(group(on: {if (on) 1})),
        mac: mac,
        still: still,
      );
      await turn(on: false);
      await t.pumpAndSettle();
      final off = await next(16);
      await turn(on: true);
      final on = await next(16);
      expect(on, lessThan(.01));
      await t.pumpAndSettle();
      expect(await next(16), on);
      await turn(on: false);
      await t.pump();
      if (mac || still) {
        expect(await next(1), off);
      } else {
        expect(await next(50), allOf(greaterThan(.3), lessThan(.8)));
        expect(await next(90), closeTo(off, .01));
      }
    }
  });

  testWidgets('held, it lets the glass through, and turns when let go', (
    t,
  ) async {
    await ready(t);
    for (final dark in [false, true]) {
      values = {0};
      await t.pumpWidget(const SizedBox());
      await show(t, foot(group()), dark: dark);
      await t.pumpAndSettle();
      final (disc, ink) = seenAt(t, await see(t), 0);
      final finger = await t.startGesture(sign(t, 0).center);
      await t.pump(const Duration(milliseconds: 150));
      await t.pump(const Duration(milliseconds: 500));
      final (held, heldInk) = seenAt(t, await see(t), 0);
      expect(
        held.r - disc.r,
        dark ? inInclusiveRange(.05, .2) : greaterThan(.25),
      );
      expect(heldInk, isSameColorAs(ink, threshold: .25));
      expect(values, {0}, reason: 'not before it is let go');
      await finger.up();
      await t.pumpAndSettle();
      expect(values, isEmpty);
    }
  });

  // Apple's on a Mac: 254 to 232 in the light and 69 to 93 in the dark under the light a press brings, on a disc as one that is on has.
  testWidgets("held with a mouse on a Mac, its place is marked, on or off", (
    t,
  ) async {
    await ready(t);
    for (final dark in [false, true]) {
      for (final on in [false, true]) {
        values = {if (on) 1};
        await t.pumpWidget(const SizedBox());
        await show(t, top(group()), dark: dark, mac: true);
        await t.pumpAndSettle();
        // Beside the sign of the button, and as far beside its disc, on glass as bright.
        final middle = sign(t, 1).center;
        List<int> beside(Seen seen, double x) =>
            seen.colour(middle + Offset(x, 0));
        final rest = beside(await see(t), -11);
        final mouse = await t.startGesture(
          middle,
          kind: PointerDeviceKind.mouse,
        );
        await t.pump();
        for (final ms in [16, 100, 500]) {
          final seen = await see(t, Duration(milliseconds: ms)),
              disc = beside(seen, -11),
              edge = beside(seen, 11);
          final name = '${dark ? 'dark' : 'light'}, on $on, $ms ms: $disc';
          // The light of the press is a level brighter on one side.
          expect(disc[1], closeTo(edge[1], 2), reason: '$name, even');
          if (on) {
            expect(
              disc[1] - rest[1],
              dark ? greaterThan(16) : inInclusiveRange(-18, -4),
              reason: name,
            );
          } else {
            expect(
              disc[0] - beside(seen, -18)[0],
              dark ? inInclusiveRange(16, 28) : inInclusiveRange(-25, -19),
              reason: name,
            );
          }
        }
        expect(values, {if (on) 1}, reason: 'not before it is let go');
        await mouse.up();
        await mouse.removePointer();
        await t.pump();
        expect(values, {if (!on) 1});
        await t.pumpAndSettle();
      }
    }
  });

  for (final way in TextDirection.values) {
    testWidgets(
      'Tab reaches the group once and the arrows go on, ${way.name}',
      (t) async {
        final rings = find.descendant(
          of: it,
          matching: find.byWidgetPredicate((w) => w is Ring && w.shown),
        );
        final right = way == TextDirection.ltr
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft,
            left = way == TextDirection.ltr
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight;
        for (final (name, bar) in [('top', top), ('foot', foot)]) {
          values = {};
          await t.pumpWidget(const SizedBox());
          await show(t, bar(group()), way: way);
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pumpAndSettle();
          expect(rings, findsOneWidget, reason: name);
          await t.sendKeyEvent(right);
          await t.pumpAndSettle();
          expect(values, isEmpty, reason: 'an arrow only moves');
          expect(rings, findsOneWidget);
          await t.sendKeyEvent(LogicalKeyboardKey.space);
          await t.pumpAndSettle();
          expect(values, {1}, reason: name);
          await t.sendKeyEvent(left);
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
          await t.pumpAndSettle();
          expect(values, {0, 1}, reason: name);
          await t.sendKeyEvent(LogicalKeyboardKey.end);
          await t.sendKeyEvent(LogicalKeyboardKey.space);
          await t.pumpAndSettle();
          expect(values, {0, 1, 2}, reason: name);
        }
      },
    );
  }

  testWidgets('a screen reader hears a group of buttons, selected or not', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await show(t, foot(group(on: const {0})));
    expect(find.bySemanticsLabel('Format'), findsOneWidget);
    for (final (i, name) in _names.indexed) {
      expect(
        t.getSemantics(find.bySemanticsLabel(name)),
        matchesSemantics(
          label: name,
          isButton: true,
          hasSelectedState: true,
          isSelected: i == 0,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
    }
    reader.dispose();
  });

  testWidgets('switched off it is grey, keeps its marks and does not answer', (
    t,
  ) async {
    await ready(t);
    for (final dark in [false, true]) {
      values = {0};
      await t.pumpWidget(const SizedBox());
      await show(t, foot(group(enabled: false)), dark: dark);
      await t.pumpAndSettle();
      final (disc, ink) = seenAt(t, await see(t), 0);
      final grey = dark ? .325 : .686;
      expect(disc.r, closeTo(grey, .02));
      expect((disc.r, disc.b), (disc.g, disc.g));
      expect(ink.r, greaterThan(disc.r + .15));
      await t.tapAt(sign(t, 0).center);
      await t.tapAt(sign(t, 1).center);
      await t.pumpAndSettle();
      expect(values, {0});
    }
  });

  testWidgets('words lie on a mark 36 high and keep whole', (t) async {
    await ready(t);
    for (final text in [1.0, 2.0]) {
      await show(t, foot(group(words: true, on: const {})), text: text);
      await t.pumpAndSettle();
      final before = await see(t);
      await show(t, foot(group(words: true, on: const {0})), text: text);
      await t.pumpAndSettle();
      final mark = (await see(t)).changed(before, by: 24),
          word = t.getRect(find.text('Bold').first);
      expect(mark.height, 36);
      expect(word.left - mark.left, closeTo(8, 1));
      expect(mark.right - word.right, closeTo(8, 1));
      expectWordsWhole(t, it);
    }
  });

  for (final (name, bar) in [('top bar', top), ('toolbar', foot)]) {
    testWidgets('those a $name has no room for go into its menu, marked', (
      t,
    ) async {
      await ready(t);
      final reader = t.ensureSemantics();
      values = {0, 7};
      await show(
        t,
        // The menu lies in an overlay.
        Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (_) => StatefulBuilder(
                builder: (_, set) => bar(toggles(set, count: 10)),
              ),
            ),
          ],
        ),
      );
      await t.pumpAndSettle();
      expect(t.getRect(it).left, greaterThanOrEqualTo(0));
      expect(t.getRect(it).right, lessThanOrEqualTo(440));
      expect(find.bySemanticsLabel(_name(7)), findsNothing);
      await t.tap(find.bySemanticsLabel('More'));
      await t.pumpAndSettle();
      for (final (i, on) in [(7, true), (8, false)]) {
        expect(
          t
              .getSemantics(find.bySemanticsLabel(_name(i)))
              .flagsCollection
              .isChecked,
          on ? CheckedState.isTrue : CheckedState.isFalse,
        );
      }
      await t.tap(find.text(_name(8)));
      await t.pumpAndSettle();
      expect(values, {0, 7, 8});
      reader.dispose();
    });
  }

  testWidgets('on a trough of its own colour it keeps the trough', (t) async {
    await show(t, foot(group(track: const Color(0x33000000))));
    expect(find.byType(GlassButtonGroup), findsNothing);
    expect(
      t
          .widgetList<DecoratedBox>(
            find.descendant(of: it, matching: find.byType(DecoratedBox)),
          )
          .map((box) => box.decoration),
      contains(
        isA<ShapeDecoration>().having(
          (trough) => trough.color,
          'colour',
          const Color(0x33000000),
        ),
      ),
    );
  });

  testWidgets('a pointer over it shows the hand', (t) async {
    await show(t, foot(group()));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(sign(t, 1).center);
    await t.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.click,
    );
  });
}

String _name(int i) => i < _names.length ? _names[i] : 'Style $i';
