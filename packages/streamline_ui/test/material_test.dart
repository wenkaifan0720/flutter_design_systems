// The material's laws: one highlighted row, capitals by language, the
// lamp's reflection under a mouse only, nothing moving at rest, a hover
// repainting its own part, the rocker's throw, and legible piano keys.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/metal.dart';
import 'package:streamline_ui/src/material/paint.dart';
import 'package:streamline_ui/src/material/touch.dart';
import 'package:streamline_ui/src/material/warm.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

List<StreamlineMenuItem> _lit(WidgetTester tester) => tester
    .widgetList<StreamlineMenuItem>(find.byType(StreamlineMenuItem))
    .where((row) => row.highlighted)
    .toList();

String _litLabel(WidgetTester tester) {
  final lit = _lit(tester);
  expect(lit, hasLength(1));
  return lit.single.label;
}

Future<ByteData> _pixels(WidgetTester tester, Finder at) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.ancestor(of: at, matching: find.byType(RepaintBoundary)).first,
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!;
  }))!;
}

int _diff(ByteData a, ByteData b) {
  var most = 0;
  for (var i = 0; i < a.lengthInBytes; i++) {
    final d = (a.getUint8(i) - b.getUint8(i)).abs();
    if (d > most) most = d;
  }
  return most;
}

double _channel(int c) {
  final s = c / 255;
  return s <= 0.04045
      ? s / 12.92
      : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
}

double _luminance(int r, int g, int b) =>
    0.2126 * _channel(r) + 0.7152 * _channel(g) + 0.0722 * _channel(b);

double _contrast(double a, double b) =>
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

/// The worst contrast between a piano key's legend, at [held], and the
/// face behind the legend's line.
Future<double> _legendContrast(
  WidgetTester tester,
  Metal m,
  double held,
) async {
  const size = Size(110, 50);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Offset.zero & size, Paint()..color = m.colors.well);
  m.pianoKey(canvas, Offset.zero & size, PV.rest, held);
  final picture = recorder.endRecording();
  final data = (await tester.runAsync(() async {
    final image = await picture.toImage(110, 50);
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!;
  }))!;
  picture.dispose();
  final ink = m.pianoLegend(held).color!;
  final legend = _luminance(
    (ink.r * 255).round(),
    (ink.g * 255).round(),
    (ink.b * 255).round(),
  );
  final depth = Metal.keyDepth(PV.rest, held);
  final middle = (size.height - 8) / 2 + depth;
  var worst = double.infinity;
  for (var y = (middle - 6).round(); y <= (middle + 6).round(); y++) {
    for (var x = 20; x < 90; x++) {
      final i = (y * 110 + x) * 4;
      final face = _luminance(
        data.getUint8(i),
        data.getUint8(i + 1),
        data.getUint8(i + 2),
      );
      worst = math.min(worst, _contrast(legend, face));
    }
  }
  return worst;
}

void main() {
  group('highlighted row', () {
    testWidgets('one row at a time, shared by pointer and keys; Enter '
        'takes it', (tester) async {
      final taken = <String>[];
      await tester.pumpWidget(
        host(
          StreamlineMenu(
            entries: [
              for (final label in const ['Rename', 'Duplicate', 'Delete'])
                StreamlineMenuEntry(
                  label: label,
                  onPressed: () => taken.add(label),
                ),
            ],
            builder: (context, anchor) => StreamlineButton(
              onPressed: anchor.toggle,
              child: const Text('Menu'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('MENU'));
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('Rename')));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Duplicate')));
      await tester.pumpAndSettle();
      expect(_litLabel(tester), 'Duplicate');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_litLabel(tester), 'Delete');
      await mouse.moveTo(tester.getCenter(find.text('Rename')));
      await tester.pumpAndSettle();
      expect(_litLabel(tester), 'Rename');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taken, ['Rename']);
    });

    testWidgets('a select\'s list lights the row under the pointer', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 260,
            child: StreamlineSelect<String>(
              label: 'To',
              items: [
                for (final c in const ['Lisbon', 'Porto', 'Seville'])
                  StreamlineSelectItem(value: c, label: c),
              ],
              value: 'Lisbon',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.tap(find.text('Lisbon'));
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Seville')));
      await tester.pumpAndSettle();
      expect(_litLabel(tester), 'Seville');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(_litLabel(tester), 'Porto');
    });
  });

  group('capitals', () {
    Future<RenderParagraph> legend(
      WidgetTester tester,
      String words, {
      Locale? locale,
      bool capitals = true,
    }) async {
      await tester.pumpWidget(
        StreamlineApp(
          theme: StreamlineThemeData.day().copyWith(
            textTheme: StreamlineThemeData.day().textTheme.copyWith(
              capitals: capitals,
            ),
          ),
          brightness: Brightness.light,
          locale: locale,
          supportedLocales: [?locale, const Locale('en', 'US')],
          home: Center(
            child: StreamlineButton(onPressed: () {}, child: Text(words)),
          ),
        ),
      );
      return tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(StreamlineButton),
          matching: find.byType(RichText),
        ),
      );
    }

    testWidgets('capitals are the language\'s own', (tester) async {
      for (final (words, locale, capitals) in const [
        ('Bitir', Locale('tr'), 'BİTİR'),
        ('Yadda saxla', Locale('az'), 'YADDA SAXLA'),
        ('Κράτηση', Locale('el'), 'ΚΡΑΤΗΣΗ'),
        // Greek words in another language's app too.
        ('Κράτηση', Locale('en', 'US'), 'ΚΡΑΤΗΣΗ'),
      ]) {
        final p = await legend(tester, words, locale: locale);
        expect(p.text.toPlainText(), capitals);
      }
      final en = await legend(tester, 'Book');
      expect(en.text.toPlainText(), 'BOOK');
    });

    testWidgets('capitals off prints every legend as written', (tester) async {
      final p = await legend(tester, 'Book', capitals: false);
      expect(p.text.toPlainText(), 'Book');
    });

    testWidgets('no tracking on Arabic, Hindi and CJK', (tester) async {
      final latin = await legend(tester, 'Book');
      expect(latin.text.style!.letterSpacing, greaterThan(0));
      for (final words in const ['احجز', 'बुक करें', '预订', '予約', '예약']) {
        final p = await legend(tester, words);
        expect(p.text.style!.letterSpacing, 0, reason: words);
      }
    });
  });

  group('reflection', () {
    testWidgets('a mouse only; it fades in 80 ms, out 150 ms, exactly under '
        'the pointer', (tester) async {
      final touch = Touch(const TestVSync());
      addTearDown(touch.dispose);
      var ticks = 0;
      touch.addListener(() => ticks++);
      touch.enter(
        const PointerEnterEvent(
          kind: PointerDeviceKind.touch,
          position: Offset(10, 10),
        ),
      );
      expect(touch.hover, 0);
      expect(ticks, 0);

      // A still pointer: in and out at once.
      touch.still = true;
      touch.enter(
        const PointerEnterEvent(
          kind: PointerDeviceKind.mouse,
          position: Offset(12, 4),
        ),
      );
      expect(touch.hover, 1);
      expect(touch.pos, const Offset(12, 4));
      touch.move(
        const PointerHoverEvent(
          kind: PointerDeviceKind.mouse,
          position: Offset(31.5, 6),
        ),
      );
      expect(touch.pos, const Offset(31.5, 6));
      touch.exit(
        const PointerExitEvent(
          kind: PointerDeviceKind.mouse,
          position: Offset(40, 6),
        ),
      );
      expect(touch.hover, 0);
      // Gone after it leaves: a move outside draws nothing.
      final before = ticks;
      touch.move(
        const PointerHoverEvent(
          kind: PointerDeviceKind.mouse,
          position: Offset(50, 6),
        ),
      );
      expect(ticks, before);
    });

    testWidgets('the fades take 80 and 150 ms, then nothing ticks', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          StreamlineButton.chrome(
            onPressed: () {},
            child: const Text('Depart'),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('DEPART')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pump(const Duration(milliseconds: 17));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 17));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    Future<(int hovered, int after)> streak(
      WidgetTester tester, {
      required StreamlineEffects effects,
      bool night = false,
    }) async {
      await tester.pumpWidget(
        host(
          StreamlineButton.chrome(
            onPressed: () {},
            child: const Text('Depart'),
          ),
          effects: effects,
          night: night,
          reduce: true,
        ),
      );
      await tester.pumpAndSettle();
      final at = find.text('DEPART');
      final rest = await _pixels(tester, at);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(at) + const Offset(-30, 0));
      await tester.pumpAndSettle();
      final hovered = await _pixels(tester, at);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      final after = await _pixels(tester, at);
      await mouse.removePointer();
      return (_diff(rest, hovered), _diff(rest, after));
    }

    testWidgets('it shows only while hovered; 0 draws nothing', (tester) async {
      final (shown, left) = await streak(
        tester,
        effects: StreamlineEffects.standard,
      );
      expect(shown, greaterThan(8));
      expect(left, 0);
      final (none, _) = await streak(tester, effects: StreamlineEffects.plain);
      expect(none, 0);
    });

    testWidgets('by night it is fainter than by day', (tester) async {
      final (day, _) = await streak(
        tester,
        effects: StreamlineEffects.standard,
      );
      final (night, _) = await streak(
        tester,
        effects: StreamlineEffects.standard,
        night: true,
      );
      expect(night, lessThan(day));
      expect(night, greaterThan(0));
    });
  });

  group('rest and repaint', () {
    testWidgets('nothing ticks at rest', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineButton.primary(
                onPressed: () {},
                child: const Text('Book'),
              ),
              StreamlineSwitch(value: true, onChanged: (_) {}),
              StreamlineCheckbox(value: true, onChanged: (_) {}),
              const SizedBox(
                width: 260,
                child: StreamlineTextField(label: 'From'),
              ),
              const SizedBox(
                width: 260,
                child: StreamlineProgressBar(value: 0.4),
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a hover repaints its own part only', (tester) async {
      const a = Key('a'), b = Key('b');
      await tester.pumpWidget(
        host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineButton.chrome(
                key: a,
                onPressed: () {},
                child: const Text('Depart'),
              ),
              StreamlineButton.chrome(
                key: b,
                onPressed: () {},
                child: const Text('Arrive'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      RenderObject paintOf(Key key) => tester.renderObject(
        find
            .descendant(of: find.byKey(key), matching: find.byType(CustomPaint))
            .first,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byKey(a)));
      var frames = 0;
      var aPainted = 0;
      for (var i = 0; i < 6; i++) {
        // After the reflection's tick, before the paint.
        SchedulerBinding.instance.scheduleFrameCallback((_) {
          frames++;
          if (paintOf(a).debugNeedsPaint) aPainted++;
          expect(paintOf(b).debugNeedsPaint, isFalse);
        });
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(frames, 6);
      expect(aPainted, greaterThan(0));
    });
  });

  group('keyboard focus', () {
    testWidgets('the first Tab repaints the part it reaches, not a link '
        'beside it', (tester) async {
      const link = Key('link');
      await tester.pumpWidget(
        host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineButton.chrome(
                onPressed: () {},
                child: const Text('Depart'),
              ),
              StreamlineLink(
                key: link,
                onPressed: () {},
                child: const Text('Conditions of carriage'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      int paints() {
        var n = 0;
        void visit(RenderObject o) {
          if (o is RenderRepaintBoundary) {
            n += o.debugSymmetricPaintCount + o.debugAsymmetricPaintCount;
          }
          o.visitChildren(visit);
        }

        visit(tester.renderObject(find.byKey(link)));
        return n;
      }

      final before = paints();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        FocusManager.instance.primaryFocus?.context?.widget,
        isNot(isA<StreamlineLink>()),
      );
      expect(paints(), before);
      // The next Tab reaches the link: its lamp lights, so it repaints.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(paints(), greaterThan(before));
    });
  });

  group('rocker', () {
    Future<List<bool>> rocker(
      WidgetTester tester, {
      bool rtl = false,
      bool reduce = false,
      List<Object?>? haptics,
    }) async {
      final changes = <bool>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics?.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      var on = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineSwitch(
              autofocus: true,
              value: on,
              onChanged: (v) => set(() {
                on = v;
                changes.add(v);
              }),
            ),
          ),
          rtl: rtl,
          reduce: reduce,
        ),
      );
      await tester.pump();
      return changes;
    }

    testWidgets('a tap, Space and Enter flip it; it is 48 tall', (
      tester,
    ) async {
      final changes = await rocker(tester);
      await tester.tap(find.byType(StreamlineSwitch));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, [true, false, true]);
      expect(
        tester.getSize(find.byType(StreamlineSwitch)).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('a drag past centre flips it; a short one springs back', (
      tester,
    ) async {
      final changes = await rocker(tester);
      final at = tester.getCenter(find.byType(StreamlineSwitch));
      // Past the slop, short of centre.
      await tester.dragFrom(at, const Offset(22, 0));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await tester.dragFrom(at, const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(changes, [true]);
    });

    testWidgets('right to left, the drag mirrors', (tester) async {
      final changes = await rocker(tester, rtl: true);
      final at = tester.getCenter(find.byType(StreamlineSwitch));
      await tester.dragFrom(at, const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await tester.dragFrom(at, const Offset(-40, 0));
      await tester.pumpAndSettle();
      expect(changes, [true]);
    });

    testWidgets('one haptic tick per crossing', (tester) async {
      final haptics = <Object?>[];
      await rocker(tester, haptics: haptics);
      await tester.tap(find.byType(StreamlineSwitch));
      await tester.pumpAndSettle();
      expect(haptics, hasLength(1));
      await tester.tap(find.byType(StreamlineSwitch));
      await tester.pumpAndSettle();
      expect(haptics, hasLength(2));
    });

    testWidgets('Reduce Motion: no snap, the tick stays', (tester) async {
      final haptics = <Object?>[];
      final changes = await rocker(tester, reduce: true, haptics: haptics);
      await tester.tap(find.byType(StreamlineSwitch));
      await tester.pump();
      await tester.pump();
      expect(changes, [true]);
      expect(haptics, hasLength(1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('a switch its app decides for', () {
    final key = GlobalKey();

    Future<void> show(
      WidgetTester tester, {
      bool on = false,
      ValueChanged<bool>? onChanged,
    }) => tester.pumpWidget(
      host(
        RepaintBoundary(
          key: key,
          child: StreamlineSwitch(value: on, onChanged: onChanged),
        ),
      ),
    );

    Future<Uint8List> pixels(WidgetTester tester) async =>
        (await tester.runAsync(() async {
          final box =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await box.toImage();
          final bytes = (await image.toByteData())!;
          image.dispose();
          return bytes.buffer.asUint8List();
        }))!;

    testWidgets('a drag whose change it refuses springs back', (tester) async {
      final asked = <bool>[];
      await show(tester, onChanged: asked.add);
      await tester.pumpAndSettle();
      final rest = await pixels(tester);
      await tester.drag(find.byType(StreamlineSwitch), const Offset(40, 0));
      await tester.pumpAndSettle();
      expect(asked, [true]);
      expect(await pixels(tester), rest);
    });

    testWidgets('turned off under the finger, it springs back', (tester) async {
      await show(tester);
      await tester.pumpAndSettle();
      final off = await pixels(tester);
      await show(tester, onChanged: (_) {});
      await tester.pumpAndSettle();
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(StreamlineSwitch)),
      );
      await finger.moveBy(const Offset(19, 0));
      await finger.moveBy(const Offset(4, 0));
      await tester.pump();
      await show(tester);
      await tester.pumpAndSettle();
      await finger.up();
      await tester.pumpAndSettle();
      expect(await pixels(tester), off);
    });

    testWidgets('its own change throws it with no tick in the hand', (
      tester,
    ) async {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await show(tester, onChanged: (_) {});
      await show(tester, on: true, onChanged: (_) {});
      await tester.pumpAndSettle();
      expect(haptics, isEmpty);
    });
  });

  testWidgets('a key travels when pressed and comes back', (tester) async {
    await tester.pumpWidget(
      host(StreamlineButton(onPressed: () {}, child: const Text('Later'))),
    );
    final at = find.text('LATER');
    final rest = tester.getTopLeft(at);
    final press = await tester.startGesture(tester.getCenter(at));
    await tester.pumpAndSettle();
    final down = tester.getTopLeft(at);
    expect(down.dy, greaterThan(rest.dy));
    expect(down.dx, rest.dx);
    await press.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(at), rest);
  });

  group('piano keys', () {
    for (final night in [false, true]) {
      testWidgets('legends read at 4.5:1 on the face, held or not, '
          '${night ? 'by night' : 'by day'}', (tester) async {
        final m = Metal(
          night ? StreamlineThemeData.night() : StreamlineThemeData.day(),
        );
        expect(await _legendContrast(tester, m, 0), greaterThan(4.5));
        expect(await _legendContrast(tester, m, 1), greaterThan(4.5));
      });
    }
  });

  group('lit fills and figures', () {
    double luminance(Color c) => c.computeLuminance();
    final palettes = {
      'day': const StreamlineColors.day(),
      'night': const StreamlineColors.night(),
      'a blue accent by day': StreamlineColors.from(
        brightness: Brightness.light,
        accent: const Color(0xFF1F5FAE),
      ),
    };
    for (final MapEntry(key: name, value: colors) in palettes.entries) {
      test('the lit accent reads at 3.4:1 on the empty slot, $name', () {
        expect(
          _contrast(luminance(colors.litAccent), luminance(colors.slot)),
          greaterThanOrEqualTo(StreamlineColors.litFillContrast),
        );
      });
    }
    test('cherry by day lights to a red near the switch\'s I', () {
      const day = StreamlineColors.day();
      final lit = HSLColor.fromColor(day.litAccent);
      final cherry = HSLColor.fromColor(day.accent);
      expect((lit.hue - cherry.hue).abs() % 360, lessThan(1));
      expect(lit.lightness, greaterThan(cherry.lightness));
    });
    for (final night in [false, true]) {
      test('the figures in a readout read at 4.5:1, lit and dim, '
          '${night ? 'by night' : 'by day'}', () {
        final m = Metal(
          night ? StreamlineThemeData.night() : StreamlineThemeData.day(),
        );
        for (final lit in [true, false]) {
          expect(
            _contrast(luminance(m.figures(lit: lit)), luminance(m.colors.slot)),
            greaterThan(4.5),
          );
        }
      });
    }
  });

  for (final night in [false, true]) {
    group('focus lamp ${night ? 'by night' : 'by day'}', () {
      // The lamp's strongest part against what it lies on: each pixel
      // focused against the same pixel unfocused, in greyscale, at its best.
      const size = Size(160, 90);
      final m = Metal(
        night ? StreamlineThemeData.night() : StreamlineThemeData.day(),
      );
      final key = stadium(const Rect.fromLTWH(14, 16, 132, 50));
      final small = stadium(const Rect.fromLTWH(62, 27, 36, 36));
      final row = rr(const Rect.fromLTWH(8, 14, 144, 52), 12);
      final cases = <String, void Function(Canvas, PV)>{
        'chrome bezel round a catalin key, on the page': (c, v) => m.catalin(
          c,
          m.frame(c, key, 3.6, false, focus: v.focus),
          m.accent,
          v,
        ),
        'seat round a custard key, on enamel': (c, v) {
          c.drawRect(Offset.zero & size, Paint()..color = m.enamel);
          m.catalin(
            c,
            m.frame(c, key, 2.6, true, focus: v.focus),
            m.neutral,
            v,
          );
        },
        'flush row on enamel': (c, v) {
          c.drawRect(Offset.zero & size, Paint()..color = m.enamel);
          m.flush(c, row, v);
        },
        'a field\'s window on its dial': (c, v) => m.window(c, row, v, false),
        'a piano key over the bank': (c, v) =>
            m.pianoKey(c, const Rect.fromLTWH(40, 10, 80, 60), v, 0),
        'a link on the page': (c, v) {
          final r = rr(const Rect.fromLTWH(30, 30, 100, 26), 6);
          m
            ..footLamp(c, r, v.focus)
            ..pool(c, r, v.focus);
        },
        'a sheet\'s drag handle': (c, v) {
          final r = stadium(const Rect.fromLTWH(54, 39, 52, 12));
          final face = m.seat(c, r, depth: 0.7);
          if (v.focus > 0) m.rimLamp(c, r.inflate(1.5), face, v.focus);
          c.drawRRect(face, m.chromePaint(face.outerRect));
        },
        'a chrome key in its gap': (c, v) => m.chromeKey(c, key, v),
        'a push-latch in its gap': (c, v) =>
            m.latch(c, const Size(44, 44), v, 0),
        'a rocker in its well': (c, v) =>
            m.rocker(c, const Size(96, 48), v, 1, false),
        'a knurled knob on the page': (c, v) =>
            m.knurled(c, const Offset(80, 45), 20, v),
        'a slider\'s knurled knob': (c, v) =>
            m.knurled(c, const Offset(80, 45), 13.5, v),
        'a small key on the page': (c, v) => m.catalin(
          c,
          m.frame(c, small, 3.2, false, focus: v.focus),
          m.neutral,
          v,
        ),
        'a small key seated on enamel': (c, v) {
          c.drawRect(Offset.zero & size, Paint()..color = m.enamel);
          m.catalin(
            c,
            m.frame(c, small, 3.2, true, focus: v.focus),
            m.neutral,
            v,
          );
        },
      };
      Future<ByteData> draw(
        WidgetTester tester,
        void Function(Canvas, PV) f,
        double focus,
      ) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..drawRect(Offset.zero & size, Paint()..color = m.colors.page);
        f(canvas, PV(focus: focus));
        final picture = recorder.endRecording();
        final data = (await tester.runAsync(() async {
          final image = await picture.toImage(
            size.width.toInt(),
            size.height.toInt(),
          );
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!;
        }))!;
        picture.dispose();
        return data;
      }

      double grey(ByteData d, int i) =>
          _luminance(d.getUint8(i), d.getUint8(i + 1), d.getUint8(i + 2));

      for (final MapEntry(key: name, value: f) in cases.entries) {
        testWidgets('its core stands 3:1 from $name', (tester) async {
          final off = await draw(tester, f, 0);
          final on = await draw(tester, f, 1);
          var best = 1.0;
          for (var i = 0; i < off.lengthInBytes; i += 4) {
            best = math.max(best, _contrast(grey(on, i), grey(off, i)));
          }
          expect(best, greaterThanOrEqualTo(3), reason: '$name: $best');
        });
      }
    });
  }

  group('error jewel', () {
    // Where the red jewel's light is, down a 300 x 76 window: the mean row
    // of its reddest pixels at the window's end.
    Future<double> jewelRow(WidgetTester tester, double? errorLine) async {
      final m = Metal(StreamlineThemeData.day());
      const size = Size(300, 76);
      final recorder = ui.PictureRecorder();
      m.window(
        Canvas(recorder),
        rr(Offset.zero & size, 12),
        PV.rest,
        false,
        error: true,
        errorLine: errorLine,
      );
      final picture = recorder.endRecording();
      final data = (await tester.runAsync(() async {
        final image = await picture.toImage(300, 76);
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!;
      }))!;
      picture.dispose();
      var sum = 0.0, n = 0;
      for (var y = 0; y < 76; y++) {
        for (var x = 250; x < 300; x++) {
          final i = (y * 300 + x) * 4;
          final r = data.getUint8(i), g = data.getUint8(i + 1);
          if (data.getUint8(i + 3) > 200 && r > 150 && r - g > 90) {
            sum += y;
            n++;
          }
        }
      }
      expect(n, greaterThan(0));
      return sum / n;
    }

    testWidgets('stands on the middle of a one-line window, however tall', (
      tester,
    ) async {
      expect(await jewelRow(tester, null), closeTo(38, 1.5));
    });
    testWidgets('stands on the first line of a window of several', (
      tester,
    ) async {
      expect(await jewelRow(tester, 25), closeTo(25, 1.5));
    });
  });

  group('warm-up', () {
    for (final night in [false, true]) {
      test('every painter draws in every state, '
          '${night ? 'by night' : 'by day'}', () {
        final m = Metal(
          night ? StreamlineThemeData.night() : StreamlineThemeData.day(),
        );
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        warmDraws(canvas, m);
        warmDraws(canvas, m, scale: 3);
        recorder.endRecording().dispose();
      });
    }
  });
}
