// Keyboard focus is shown in light the part's own build gives off, with no
// line drawn round it, by day and by night: a raised key's light leaks from
// under it onto the housing, deepest along its foot and never over its top;
// a window (a field, a well, a chosen chip or radio) lights its backlight,
// brightest along its foot and all of it inside the window; a printed part
// (a text key, a link, a selector position) lights a lamp beside it, clear of
// its words. Focus on a switch or a chip changes no lamp in its row, so it is
// never read as on or selected. A stepper's keys and window stay one height
// at any text size and step within their bounds, and a selector's lamps stand
// beside their words.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_parts.dart';
import 'package:appliance_ui/src/appliance/shared/backlight.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _frame = GlobalKey();

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 1688);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApplianceApp(
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: ApplianceHost(brightness: brightness, child: app!),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 80),
          // The part on the panel it stands on, so the capture holds what
          // is round it.
          child: RepaintBoundary(
            key: _frame,
            child: Builder(
              builder: (context) => ColoredBox(
                color: ApplianceTheme.of(context).colors.surface,
                child: Padding(padding: const EdgeInsets.all(16), child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<(Uint8List, int)> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return (data!.buffer.asUint8List(), image.width);
    } finally {
      image.dispose();
    }
  }))!;
}

// How far pixel [i] moved between [a] and [b], its strongest channel.
int _moved(Uint8List a, Uint8List b, int i) => math.max(
  (a[i] - b[i]).abs(),
  math.max((a[i + 1] - b[i + 1]).abs(), (a[i + 2] - b[i + 2]).abs()),
);

// How far pixel [i] stands from pixel [j] in one capture, its strongest
// channel.
int _apart(Uint8List a, int i, int j) => math.max(
  (a[i] - a[j]).abs(),
  math.max((a[i + 1] - a[j + 1]).abs(), (a[i + 2] - a[j + 2]).abs()),
);

// The logical point of pixel [i] of a capture [width] pixels wide, at 2x.
Offset _point(int i, int width) =>
    Offset(((i ~/ 4) % width + 0.5) / 2, ((i ~/ 4) ~/ width + 0.5) / 2);

// The surface showing focus that [face] (in the capture's logical pixels)
// stands for: what it is moulded as decides how its focus shows.
ApplianceSurfaceDecoration _decorationOf(WidgetTester tester, Finder face) {
  final w = tester.widget(face);
  return w is AnimatedApplianceSurface
      ? w.decoration
      : (w as ApplianceSurface).decoration;
}

// Checks the focus light between [before] and [after] against how [face]
// (its rect in the capture, logical pixels) is moulded, and returns how many
// pixels it lit.
//
// A raised part (lift above 0) leaks its light from under it: nothing over
// its top edge or on its own face, more under its foot than at its sides,
// and nothing past the leak's reach, so no closed line round it. A window
// (lift under -0.4) lights its backlight inside itself, brighter along its
// foot than at its top. A level, printed part lights a lamp beside it: all
// of the light round that lamp, but for the part's own lamps in [ownLamps]
// (a pilot lamp may brighten under focus).
int _expectFocusLight(
  Uint8List before,
  Uint8List after,
  int width,
  Rect face,
  ApplianceSurfaceDecoration decoration, {
  TextDirection direction = TextDirection.ltr,
  List<Rect> ownLamps = const [],
  String name = '',
}) {
  var lit = 0;
  if (decoration.lift > 0) {
    var onTop = 0, onFace = 0, under = 0, beside = 0, past = 0;
    final reach = Rect.fromLTRB(
      face.left - 12,
      face.top,
      face.right + 12,
      face.bottom + applianceLeakReach + 3 * applianceLeakBlur,
    );
    // The plastic as it is moulded, round or pill-shaped corners and all,
    // short of its anti-aliased edge.
    final plastic =
        (decoration.circle
                ? RRect.fromRectAndRadius(
                    face,
                    Radius.circular(face.shortestSide / 2),
                  )
                : decoration.radius.toRRect(face))
            .deflate(2);
    for (var i = 0; i + 3 < before.length; i += 4) {
      if (_moved(before, after, i) < 4) continue;
      final at = _point(i, width);
      lit++;
      if (at.dy < face.top) {
        onTop++;
      } else if (plastic.contains(at)) {
        onFace++;
      } else if (at.dy > face.bottom) {
        under++;
      } else {
        beside++;
      }
      if (!reach.contains(at)) past++;
    }
    expect(onTop, 0, reason: '$name: light over its top edge');
    expect(onFace, 0, reason: '$name: light drawn on the key itself');
    expect(under, greaterThan(beside), reason: '$name: light not at its foot');
    expect(past, 0, reason: '$name: light past the leak');
  } else if (decoration.lift < -0.4) {
    var outside = 0;
    var top = 0, foot = 0;
    final band = face.height / 5;
    for (var i = 0; i + 3 < before.length; i += 4) {
      final d = _moved(before, after, i);
      final at = _point(i, width);
      if (at.dy >= face.top && at.dy < face.top + band) top += d;
      if (at.dy > face.bottom - band && at.dy <= face.bottom) foot += d;
      if (d < 4) continue;
      lit++;
      if (!face.inflate(1).contains(at)) outside++;
    }
    expect(outside, 0, reason: '$name: the backlight escaped its window');
    expect(foot, greaterThan(top), reason: '$name: not brightest at its foot');
  } else {
    final lamp = applianceFocusLampAt(face, direction);
    // The lamp's lens and its halo, blurred three times over.
    const reach = applianceFocusLampSize / 2 + 3 + 3 * 3;
    var astray = 0;
    for (var i = 0; i + 3 < before.length; i += 4) {
      if (_moved(before, after, i) < 4) continue;
      final at = _point(i, width);
      if (ownLamps.any((own) => own.inflate(1).contains(at))) continue;
      lit++;
      if ((at - lamp).distance > reach) astray++;
    }
    expect(astray, 0, reason: '$name: light away from its lamp');
  }
  expect(lit, greaterThan(0), reason: '$name: no light');
  return lit;
}

// How far the lens of each lamp in [lamps] (logical rects in the capture)
// moved: a lamp that says on never brightens for focus.
int _lampMoved(Uint8List before, Uint8List after, int width, List<Rect> lamps) {
  var most = 0;
  for (var i = 0; i + 3 < before.length; i += 4) {
    final at = _point(i, width);
    if (!lamps.any((lamp) => lamp.deflate(1).contains(at))) continue;
    most = math.max(most, _moved(before, after, i));
  }
  return most;
}

void _traditionalFocus() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

// The surface showing focus, and its face's focus light.
Finder _focusedFace() => find.descendant(
  of: find.byKey(_frame),
  matching: find.byWidgetPredicate(
    (w) =>
        (w is AnimatedApplianceSurface && w.decoration.focus.a > 0) ||
        (w is ApplianceSurface && w.decoration.focus.a > 0),
  ),
);

void main() {
  setUpAll(applianceLoadFonts);

  final parts = <String, Widget>{
    'key': ApplianceButton(onPressed: () {}, child: const Text('Save')),
    'signal key': ApplianceButton.filled(
      onPressed: () {},
      child: const Text('Add entry'),
    ),
    'radio': RadioGroup<int>(
      groupValue: 1,
      onChanged: (_) {},
      child: const ApplianceRadio<int>(value: 1),
    ),
    'checkbox': ApplianceCheckbox(value: false, onChanged: (_) {}),
    'switch, on': ApplianceSwitch(value: true, onChanged: (_) {}),
    'chip': ApplianceChip(
      const Text('Planning'),
      selected: true,
      onSelected: (_) {},
    ),
    'selector': SizedBox(
      width: 320,
      child: ApplianceSegmentedButton<int>(
        segments: const [
          ApplianceSegment(value: 0, label: Text('Low')),
          ApplianceSegment(value: 1, label: Text('Normal')),
          ApplianceSegment(value: 2, label: Text('High')),
        ],
        value: 2,
        onChanged: (_) {},
      ),
    ),
    'field': const SizedBox(width: 300, child: ApplianceTextField()),
    'stepper': ApplianceStepper(value: 45, min: 5, max: 480, onChanged: (_) {}),
    'time picker': ApplianceTimePicker(
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: (_) {},
    ),
  };
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in parts.entries) {
      testWidgets('a focused $name shows its focus in its own light by '
          '${brightness.name}', (tester) async {
        _traditionalFocus();
        await _show(tester, part, brightness: brightness);
        final lamps = [
          for (final lamp in find.byType(ApplianceLamp).evaluate())
            tester.getRect(find.byWidget(lamp.widget)),
        ];
        final (before, width) = await _pixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final (after, _) = await _pixels(tester);
        final origin = tester.getTopLeft(find.byKey(_frame));
        final face = _focusedFace().first;
        _expectFocusLight(
          before,
          after,
          width,
          tester.getRect(face).shift(-origin),
          _decorationOf(tester, face),
          ownLamps: [for (final lamp in lamps) lamp.shift(-origin)],
          name: name,
        );
      });
    }
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('a stepper\'s keys and window are one height at ${scale}x', (
      tester,
    ) async {
      await _show(
        tester,
        ApplianceStepper(value: 480, min: 5, max: 480, onChanged: (_) {}),
        textScale: scale,
      );
      final figure = tester.getRect(find.text('480'));
      final window = tester.getRect(
        find
            .ancestor(
              of: find.text('480'),
              matching: find.byType(ApplianceSurface),
            )
            .first,
      );
      final keys = tester
          .widgetList<AnimatedApplianceSurface>(
            find.descendant(
              of: find.byType(ApplianceStepper),
              matching: find.byType(AnimatedApplianceSurface),
            ),
          )
          .map((w) => tester.getRect(find.byWidget(w)))
          .toList();
      expect(keys, hasLength(2));
      for (final key in keys) {
        expect(key.height, moreOrLessEquals(window.height, epsilon: 0.5));
        expect(key.top, moreOrLessEquals(window.top, epsilon: 0.5));
      }
      // The figures have room either side, and are not cut.
      expect(figure.left - window.left, greaterThanOrEqualTo(8));
      expect(window.right - figure.right, greaterThanOrEqualTo(8));
      expect(tester.takeException(), isNull);
    });
  }

  for (final brightness in Brightness.values) {
    for (final (name, part, words) in [
      (
        'text button',
        ApplianceButton.text(
          onPressed: () {},
          child: const Text('Delivery and returns'),
        ),
        'Delivery and returns',
      ),
      ('link', ApplianceLink(const Text('Terms'), onPressed: () {}), 'Terms'),
    ]) {
      testWidgets('a focused $name lights a lamp clear of its words by '
          '${brightness.name}', (tester) async {
        _traditionalFocus();
        await _show(tester, part, brightness: brightness);
        final (before, width) = await _pixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final (after, _) = await _pixels(tester);
        final origin = tester.getTopLeft(find.byKey(_frame));
        final face = _focusedFace().first;
        final decoration = _decorationOf(tester, face);
        // Printed on the panel, level with it: no plate, a lamp.
        expect(decoration.lift, inInclusiveRange(-0.4, 0));
        _expectFocusLight(
          before,
          after,
          width,
          tester.getRect(face).shift(-origin),
          decoration,
          name: name,
        );
        // The words' ink: what in their box stands off the face behind them
        // (the box's corner, clear of the letters).
        final text = tester.getRect(find.text(words)).shift(-origin);
        final corner =
            ((text.top * 2).ceil() * width + (text.left * 2).ceil() + 1) * 4;
        final lamp = applianceFocusLampAt(
          tester.getRect(face).shift(-origin),
          TextDirection.ltr,
        );
        var onInk = 0, atLamp = 0, ink = 0;
        for (var i = 0; i + 3 < before.length; i += 4) {
          final at = _point(i, width);
          if ((at - lamp).distance < applianceFocusLampSize / 2) {
            atLamp = math.max(atLamp, _moved(before, after, i));
          }
          if (text.contains(at) && _apart(before, i, corner) > 48) {
            ink++;
            onInk = math.max(onInk, _moved(before, after, i));
          }
        }
        expect(ink, greaterThan(0), reason: 'no words found');
        // The lamp lights clear of the letters: at most a breath of its halo
        // reaches their ink, a tenth of the light at its lens.
        expect(
          onInk * 10,
          lessThan(atLamp),
          reason:
              'the light crossed the words ($onInk on them, $atLamp at '
              'the lamp)',
        );
      });
    }
  }

  // A part whose lamp is already lit cannot show focus by its lamp alone, so
  // focus shows in the part's own light as well (a raised key's leak, a
  // window's backlight, a printed part's lamp beside it), as it does where
  // the lamp is dark.
  final lit = <String, Widget>{
    'chosen selector position': SizedBox(
      width: 320,
      child: ApplianceSegmentedButton<int>(
        segments: const [
          ApplianceSegment(value: 0, label: Text('Low')),
          ApplianceSegment(value: 1, label: Text('Normal')),
          ApplianceSegment(value: 2, label: Text('High')),
        ],
        value: 2,
        onChanged: (_) {},
      ),
    ),
    'chosen radio': RadioGroup<int>(
      groupValue: 1,
      onChanged: (_) {},
      child: const ApplianceRadio<int>(value: 1),
    ),
    'chosen preset in a group': ApplianceRadioGroup<String>(
      options: const ['standard', 'next'],
      value: 'next',
      labelOf: (o) => o == 'next' ? 'Next day' : 'Standard',
      onChanged: (_) {},
    ),
    'switch, on': ApplianceSwitch(value: true, onChanged: (_) {}),
    'switch, off': ApplianceSwitch(value: false, onChanged: (_) {}),
    'selected chip': ApplianceChip(
      const Text('Planning'),
      selected: true,
      onSelected: (_) {},
    ),
    'chip, not selected': ApplianceChip(
      const Text('On offer'),
      onSelected: (_) {},
    ),
  };
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: part) in lit.entries) {
      testWidgets('a focused $name shows its focus beside its lamp by '
          '${brightness.name}', (tester) async {
        _traditionalFocus();
        await _show(tester, part, brightness: brightness);
        final origin = tester.getTopLeft(find.byKey(_frame));
        final lamps = [
          for (final lamp in find.byType(ApplianceLamp).evaluate())
            tester.getRect(find.byWidget(lamp.widget)).shift(-origin),
        ];
        final (before, width) = await _pixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final (after, _) = await _pixels(tester);
        final face = _focusedFace().first;
        _expectFocusLight(
          before,
          after,
          width,
          tester.getRect(face).shift(-origin),
          _decorationOf(tester, face),
          ownLamps: lamps,
          name: name,
        );
      });
    }
  }

  // Beside a neighbour that is on or selected, each switch and chip in turn
  // takes the focus: it shows in its own light, and no lamp in the row
  // changes, so focus is never read as on or selected.
  final rows = <String, Widget>{
    'switches': Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ApplianceSwitch(value: true, onChanged: (_) {}),
        const SizedBox(height: ApplianceSpacing.small),
        ApplianceSwitch(value: false, onChanged: (_) {}),
      ],
    ),
    'chips': Wrap(
      spacing: ApplianceSpacing.small,
      children: [
        ApplianceChip(
          const Text('Planning'),
          selected: true,
          onSelected: (_) {},
        ),
        ApplianceChip(const Text('On offer'), onSelected: (_) {}),
        ApplianceChip(const Text('In stock'), onSelected: (_) {}),
      ],
    ),
  };
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: row) in rows.entries) {
      testWidgets('focus on a row of $name leaves the lamps to mean on by '
          '${brightness.name}', (tester) async {
        _traditionalFocus();
        await _show(tester, row, brightness: brightness);
        final (rest, width) = await _pixels(tester);
        final origin = tester.getTopLeft(find.byKey(_frame));
        final lamps = [
          for (final lamp in find.byType(ApplianceLamp).evaluate())
            ((lamp.renderObject! as RenderBox).localToGlobal(Offset.zero) &
                    (lamp.renderObject! as RenderBox).size)
                .shift(-origin),
        ];
        final parts = name == 'chips' ? 3 : 2;
        expect(lamps, hasLength(parts));
        for (var part = 0; part < parts; part++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          final (focused, _) = await _pixels(tester);
          // A lamp's lens: a lit window round it may warm the panel beside
          // the lamp, never the lamp.
          expect(
            _lampMoved(rest, focused, width, lamps),
            lessThan(4),
            reason: 'Focus on $name $part changed a lamp',
          );
          final face = _focusedFace().first;
          _expectFocusLight(
            rest,
            focused,
            width,
            tester.getRect(face).shift(-origin),
            _decorationOf(tester, face),
            name: '$name $part',
          );
        }
      });
    }
  }

  testWidgets('a stepper moves by its step and stops at its bounds', (
    tester,
  ) async {
    var value = 45;
    Future<void> show() => _show(
      tester,
      ApplianceStepper(
        value: value,
        min: 5,
        max: 480,
        step: 15,
        semanticLabel: 'Estimate',
        onChanged: (v) => value = v,
      ),
    );
    // Unnamed keys are named by their signed step in the reader's digits.
    final decrease = find.bySemanticsLabel('Estimate −15');
    final increase = find.bySemanticsLabel('Estimate +15');
    await show();
    await tester.tap(increase);
    expect(value, 60);
    await show();
    await tester.tap(decrease);
    await show();
    await tester.tap(decrease);
    expect(value, 30);
    // A step past a bound stops at the bound, and that key goes dark.
    value = 10;
    await show();
    await tester.tap(decrease);
    expect(value, 5);
    await show();
    expect(tester.getSemantics(decrease), isSemantics(isEnabled: false));
    await tester.tap(decrease, warnIfMissed: false);
    expect(value, 5);
    value = 470;
    await show();
    await tester.tap(increase);
    expect(value, 480);
    await show();
    expect(tester.getSemantics(increase), isSemantics(isEnabled: false));
    await tester.tap(increase, warnIfMissed: false);
    expect(value, 480);
  });

  testWidgets('a selector\'s lamps stand beside their words', (tester) async {
    await _show(
      tester,
      SizedBox(
        width: 360,
        child: ApplianceSegmentedButton<int>(
          segments: const [
            ApplianceSegment(value: 0, label: Text('Low')),
            ApplianceSegment(value: 1, label: Text('Normal')),
            ApplianceSegment(value: 2, label: Text('High')),
          ],
          value: 2,
          onChanged: (_) {},
        ),
      ),
    );
    final lamps = find.descendant(
      of: find.byType(ApplianceSegmentedButton<int>),
      matching: find.byType(ApplianceLamp),
    );
    expect(lamps, findsNWidgets(3));
    for (final (i, word) in ['Low', 'Normal', 'High'].indexed) {
      final lamp = tester.getRect(lamps.at(i));
      final text = tester.getRect(find.text(word));
      expect(text.left - lamp.right, inInclusiveRange(4, 12), reason: word);
      expect(
        lamp.center.dy,
        moreOrLessEquals(text.center.dy, epsilon: 2),
        reason: word,
      );
      expect(tester.widget<ApplianceLamp>(lamps.at(i)).lit, i == 2);
    }
  });

  for (final direction in TextDirection.values) {
    testWidgets('a phone\'s selector with glyphs keeps one row at 1x in '
        '${direction.name}', (tester) async {
      await _show(
        tester,
        Directionality(
          textDirection: direction,
          child: SizedBox(
            width: 326,
            child: ApplianceSegmentedButton<int>(
              segments: const [
                ApplianceSegment(
                  value: 0,
                  label: Text('Light'),
                  icon: Icon(LucideIcons.sun),
                ),
                ApplianceSegment(
                  value: 1,
                  label: Text('Dark'),
                  icon: Icon(LucideIcons.moon),
                ),
                ApplianceSegment(
                  value: 2,
                  label: Text('System'),
                  icon: Icon(LucideIcons.monitor),
                ),
              ],
              value: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final lamps = find.byType(ApplianceLamp);
      final icons = find.byType(Icon);
      final rtl = direction == TextDirection.rtl;
      for (final (i, word) in ['Light', 'Dark', 'System'].indexed) {
        final lamp = tester.getRect(lamps.at(i));
        final icon = tester.getRect(icons.at(i));
        final text = tester.getRect(find.text(word));
        // One row: lamp, glyph, words, centred on one line.
        expect(icon.center.dy, moreOrLessEquals(text.center.dy, epsilon: 2));
        expect(lamp.center.dy, moreOrLessEquals(text.center.dy, epsilon: 2));
        if (rtl) {
          expect(lamp.left, greaterThan(icon.right), reason: word);
          expect(icon.left, greaterThan(text.right), reason: word);
        } else {
          expect(lamp.right, lessThan(icon.left), reason: word);
          expect(icon.right, lessThan(text.left), reason: word);
        }
      }
    });
  }

  testWidgets('a stacked selector keeps each lamp over its words at 2x', (
    tester,
  ) async {
    await _show(
      tester,
      SizedBox(
        width: 326,
        child: ApplianceSegmentedButton<int>(
          segments: const [
            ApplianceSegment(
              value: 0,
              label: Text('Light'),
              icon: Icon(LucideIcons.sun),
            ),
            ApplianceSegment(
              value: 1,
              label: Text('Dark'),
              icon: Icon(LucideIcons.moon),
            ),
            ApplianceSegment(
              value: 2,
              label: Text('System'),
              icon: Icon(LucideIcons.monitor),
            ),
          ],
          value: 0,
          onChanged: (_) {},
        ),
      ),
      textScale: 2,
    );
    final lamps = find.descendant(
      of: find.byType(ApplianceSegmentedButton<int>),
      matching: find.byType(ApplianceLamp),
    );
    expect(lamps, findsNWidgets(3));
    for (final (i, word) in ['Light', 'Dark', 'System'].indexed) {
      final lamp = tester.getRect(lamps.at(i));
      final text = tester.getRect(find.text(word));
      expect(lamp.bottom, lessThanOrEqualTo(text.top), reason: word);
      expect(text.top - lamp.bottom, lessThanOrEqualTo(12), reason: word);
      expect(tester.widget<ApplianceLamp>(lamps.at(i)).lit, i == 0);
      expect(
        tester.renderObject<RenderParagraph>(find.text(word)).size.height,
        lessThan(2 * 20 * 1.5),
        reason: '$word wrapped',
      );
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('a switch\'s slot is lit when on by ${brightness.name}', (
      tester,
    ) async {
      Color slot(bool on) => tester
          .widget<AnimatedApplianceSurface>(
            find
                .descendant(
                  of: find.byType(ApplianceSwitch),
                  matching: find.byType(AnimatedApplianceSurface),
                )
                .first,
          )
          .decoration
          .top;
      await _show(
        tester,
        ApplianceSwitch(value: false, onChanged: (_) {}),
        brightness: brightness,
      );
      final off = slot(false);
      await _show(
        tester,
        ApplianceSwitch(value: true, onChanged: (_) {}),
        brightness: brightness,
      );
      final c = ApplianceTheme.of(tester.element(find.byType(ApplianceSwitch)))
          .colors;
      expect(slot(true).toARGB32(), c.signal.toARGB32());
      expect(off.toARGB32(), c.trough.toARGB32());
      final light = applianceFocusLight(
        c.focus,
        c.signal,
        bottom: Color.lerp(c.signal, c.signalBottom, 0.5),
        color: c.onSignal,
      );
      expect(
        light.r,
        greaterThan(light.b),
        reason: 'The signal emits warm light',
      );
      expect(light.computeLuminance(), greaterThan(c.focus.computeLuminance()));
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      'a menu command depresses only during a held press in ${brightness.name}',
      (tester) async {
        Future<void> show(Set<WidgetState> states) => _show(
          tester,
          SizedBox(
            width: 210,
            child: ApplianceMenuRow(
              label: const Text('Reorder'),
              states: states,
            ),
          ),
          brightness: brightness,
        );
        double depth() => tester
            .widget<AnimatedApplianceSurface>(
              find.byType(AnimatedApplianceSurface),
            )
            .decoration
            .lift;
        await show({});
        final (idle, _) = await _pixels(tester);
        for (final state in [WidgetState.hovered, WidgetState.focused]) {
          await show({state});
          final (lit, _) = await _pixels(tester);
          expect(lit, isNot(orderedEquals(idle)), reason: state.name);
          expect(depth(), 0);
        }
        await show({WidgetState.pressed});
        expect(depth(), lessThan(0));
      },
    );
  }
}
