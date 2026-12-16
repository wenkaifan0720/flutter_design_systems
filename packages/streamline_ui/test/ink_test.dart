// The web draws Streamline's shapes through one shader program (see
// ink.dart): it draws what the canvas's own calls draw, no two shapes share
// its numbers, and the parts leave the renderer few other programs to
// compile.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/ink.dart';
import 'package:streamline_ui/src/material/metal.dart';
import 'package:streamline_ui/src/material/paint.dart';
import 'package:streamline_ui/src/material/touch.dart';
import 'package:streamline_ui/streamline_ui.dart';

/// Every material in the states that change what it draws, by name.
Map<String, void Function(Canvas)> _materials(
  StreamlineThemeData theme,
  TickerProvider vsync,
) {
  final m = Metal(theme);
  final mirrored = Metal(theme, rtl: true);
  final touch = Touch(vsync)
    ..hover = 1
    ..pos = const Offset(60, 22);
  addTearDown(touch.dispose);
  final over = PV(press: 0.4, touch: touch);
  final down = PV(press: 1, on: 1, focus: 1, touch: touch);
  final key = stadium(const Rect.fromLTWH(0, 0, 120, 46));
  final day = stadium(const Rect.fromLTWH(0, 0, 38, 38));
  final card = rr(const Rect.fromLTWH(0, 0, 180, 120), 14);
  final row = rr(const Rect.fromLTWH(0, 0, 180, 40), 8);
  final field = rr(const Rect.fromLTWH(0, 0, 180, 48), 12);
  const strip = Rect.fromLTWH(0, 0, 180, 16);
  return {
    'a shadow': (c) => softShadow(c, key, blur: 8, dy: 3),
    'a recess': (c) =>
        innerShadowAll(c, card, 2.4, const Color(0x73000000), dy: 1.4),
    'a panel': (c) => m.panel(c, card, 3),
    'a panel, right to left': (c) => mirrored.panel(c, card, 3),
    'a seat': (c) => m.seat(c, field),
    'a focused frame': (c) => m.frame(c, key, 3.6, false, focus: 1),
    'a key': (c) =>
        m.catalin(c, m.frame(c, key, 3.6, false), m.accent, PV.rest),
    'a key under a mouse': (c) =>
        m.catalin(c, m.frame(c, key, 3.6, false), m.neutral, over),
    'a key held down': (c) => m.catalin(
      c,
      m.frame(c, day, 3, true, focus: 1),
      m.accent,
      down,
      latch: 1.8,
    ),
    'a chrome key': (c) => m.chromeKey(c, key, over),
    'a chrome key held down': (c) => m.chromeKey(c, key, down),
    'a window': (c) => m.window(c, field, PV.rest, true),
    'a focused window': (c) =>
        m.window(c, field, PV(focus: 1, touch: touch), false, error: true),
    'an instrument': (c) => m.instrument(c, field, true),
    'a flush row': (c) => m.flush(c, row, over, latch: 1, lamp: 1),
    'a latch': (c) => m.latch(c, const Size(44, 44), down, 1),
    'a rocker': (c) => m.rocker(c, const Size(72, 44), over, 0.6, false),
    'a slot': (c) => m.slot(c, stadium(strip), true, lit: 1, litTo: 90),
    'a piano key': (c) =>
        m.pianoKey(c, const Rect.fromLTWH(0, 0, 90, 48), over, 1, first: true),
    'a bank': (c) => m.pianoBank(c, const Rect.fromLTWH(0, 0, 180, 60), false),
    'a pilot lamp': (c) => m.pilot(c, const Offset(20, 20), 5, m.accent),
    'a jewel': (c) => m.jewel(c, const Offset(20, 20), 7.5, 1),
    'a rod': (c) => m.rod(c, const Rect.fromLTWH(0, 0, 180, 7)),
    'a crest': (c) => m.crest(c, 90),
    'lamp cells': (c) => m.lampCells(c, strip, true, (i, n) => i / n),
    'a groove': (c) => m.groove(c, const Offset(0, 8), 180),
  };
}

void main() {
  final themes = {
    'day': StreamlineThemeData.day(),
    'night': StreamlineThemeData.night(),
  };

  tearDown(() => InkProgram.debugUse(null));

  Future<ui.FragmentProgram> program(WidgetTester tester) async =>
      (await tester.runAsync(
        () => ui.FragmentProgram.fromAsset('shaders/streamline.frag'),
      ))!;

  Future<Uint8List> shoot(
    WidgetTester tester,
    Color page,
    void Function(Canvas) draw,
  ) async => (await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(2)
      ..drawColor(page, BlendMode.src)
      ..translate(30, 30);
    InkShaders().paint(() => draw(canvas));
    final picture = recorder.endRecording();
    final image = await picture.toImage(480, 360);
    final bytes = await image.toByteData();
    picture.dispose();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }))!;

  for (final MapEntry(key: time, value: theme) in themes.entries) {
    testWidgets('one program draws what the canvas draws, by $time', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final one = await program(tester);
      for (final MapEntry(key: name, value: draw) in _materials(
        theme,
        tester,
      ).entries) {
        InkProgram.debugUse(null);
        final canvas = await shoot(tester, theme.colors.page, draw);
        InkProgram.debugUse(one);
        final ink = await shoot(tester, theme.colors.page, draw);
        var sum = 0;
        var off = 0;
        for (var i = 0; i < ink.length; i++) {
          final d = (ink[i] - canvas[i]).abs();
          sum += d;
          if (d > 4) off++;
        }
        // Of 255 levels. Only edges may differ by more: this test's renderer
        // smooths them in a way of its own, the web's as the program does.
        expect(sum / ink.length, lessThan(0.35), reason: '$name, on average');
        expect(off / ink.length, lessThan(0.01), reason: '$name, its edges');
      }
    });

    testWidgets('one program leaves few others to compile, by $time', (
      tester,
    ) async {
      InkProgram.debugUse(await program(tester));
      final calls = _Calls();
      for (final draw in _materials(theme, tester).values) {
        InkShaders().paint(() => draw(calls));
      }
      expect(calls.kinds, hasLength(lessThanOrEqualTo(8)));
      expect(calls.shaders, isNotEmpty);
    });
  }

  testWidgets('a part squeezed to nothing still paints', (tester) async {
    final one = await program(tester);
    final m = Metal(themes['day']!);
    for (final program in [null, one]) {
      InkProgram.debugUse(program);
      for (final size in const [Size(0, 46), Size(120, 0), Size.zero]) {
        final key = stadium(Offset.zero & size);
        await shoot(tester, m.colors.page, (c) {
          m
            ..catalin(c, m.frame(c, key, 3.6, false), m.accent, PV.rest)
            ..chromeKey(c, key, PV.rest)
            ..flush(c, key, PV.rest, latch: 1)
            ..window(c, key, PV.rest, true);
        });
      }
    }
  });

  testWidgets('every shape on the screen has a shader of its own', (
    tester,
  ) async {
    InkProgram.debugUse(await program(tester));
    final m = Metal(themes['day']!);
    final shown = _Calls();
    final turns = ValueNotifier(0);
    addTearDown(turns.dispose);
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(
          child: InkPaint(
            size: const Size(120, 46),
            painter: _Keys(m, shown, turns),
          ),
        ),
      ),
    );
    final seen = <List<Object>>[];
    for (var i = 0; i < 12; i++) {
      // The web's renderers read a shader's numbers as they show a frame, so
      // neither this picture's shapes nor the last one's may share one.
      final now = [...shown.shaders];
      expect(now, isNotEmpty);
      expect(now.toSet(), hasLength(now.length));
      if (seen.isNotEmpty) {
        expect(now.toSet().intersection(seen.last.toSet()), isEmpty);
      }
      seen.add(now);
      shown.shaders.clear();
      turns.value++;
      await tester.pump(const Duration(milliseconds: 16));
    }
    // They are used again once those pictures are gone.
    final all = {for (final shaders in seen) ...shaders};
    expect(all.length, lessThanOrEqualTo(5 * seen.first.length));
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });
}

class _Keys extends CustomPainter {
  _Keys(this.m, this.calls, Listenable turns) : super(repaint: turns);

  final Metal m;
  final _Calls calls;

  @override
  void paint(Canvas canvas, Size size) =>
      m.chromeKey(calls, stadium(Offset.zero & size), PV.rest);

  @override
  bool shouldRepaint(_Keys old) => true;
}

/// Collects the kinds of drawing it is asked for, each of which the web's
/// renderer compiles at least one program for.
class _Calls implements Canvas {
  final Set<String> kinds = {};

  /// The shaders it was given, one for each shape.
  final List<Object> shaders = [];

  // The clips in force, one entry for each save.
  final List<String> _clips = [''];

  @override
  void save() => _clips.add(_clips.last);

  @override
  void saveLayer(Rect? bounds, Paint paint) => save();

  @override
  void restore() => _clips.removeLast();

  @override
  dynamic noSuchMethod(Invocation call) {
    final name = '${call.memberName}'.split('"')[1];
    if (name.startsWith('clip')) _clips.last = '${_clips.last} in a $name';
    if (!name.startsWith('draw')) return null;
    final paint = call.positionalArguments.whereType<Paint>().firstOrNull;
    if (paint?.shader case final ui.FragmentShader shader) shaders.add(shader);
    final fill = switch (paint) {
      null => '',
      Paint(shader: ui.FragmentShader()) => ' in ink',
      Paint(maskFilter: _?) => ' blurred',
      Paint(shader: _?) => ' in a gradient',
      _ => '',
    };
    final line = paint?.style == PaintingStyle.stroke ? ' outlined' : '';
    kinds.add('$name$line$fill${_clips.last}');
    return null;
  }
}
