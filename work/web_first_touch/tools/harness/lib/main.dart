import 'dart:async';
import 'dart:js_interop';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';
import 'package:liquid_glass_design_ui/src/warm_extra.dart';

@JS('_warming')
external set warming(int? i);
@JS('_names')
external set names(JSArray<JSString> all);
@JS('_compare')
external set compare(String s);
@JS('_main')
external set mainRuns(JSAny? v);
@JS('_done')
external set done(bool v);
@JS('_only')
external String? get only;

final trial = ValueNotifier<void Function(ui.Canvas)?>(null);

class _Ground extends CustomPainter {
  _Ground() : super(repaint: trial);
  @override
  void paint(ui.Canvas c, ui.Size size) {
    c.drawPaint(ui.Paint()..color = const ui.Color(0xFFF2F2F7));
    if (trial.value case final draw?) {
      c.save();
      draw(c);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Ground old) => false;
}

Future<void> main() async {
  mainRuns = "main began".toJS;
  WidgetsFlutterBinding.ensureInitialized();
  mainRuns = 'the binding is there'.toJS;
  runWidget(
    View(
      view: ui.PlatformDispatcher.instance.implicitView!,
      child: CustomPaint(painter: _Ground(), size: ui.Size.infinite),
    ),
  );
  await GlassPrograms.bring(GlassProgram.values);
  await WidgetsBinding.instance.endOfFrame;
  await Future<void>.delayed(const Duration(milliseconds: 300));
  final dot = ui.PictureRecorder();
  ui.Canvas(dot).drawPaint(ui.Paint());
  final page = dot.endRecording(),
      image = page.toImageSync(64, 64),
      size = WarmUp.size;
  final old = WarmUp.drawings(image);
  compare = await same();
  final all = [
    for (final (i, d) in old.indexed) ('old $i', d.draw, d.onPage),
    ...extra(image),
  ];
  names = [
    for (final (name, _, onPage) in all) '$name${onPage ? ' page' : ''}'.toJS,
  ].toJS;
  final chosen = only?.split(',').map(int.parse).toSet();
  for (final (i, (_, draw, onPage)) in all.indexed) {
    if (chosen != null && !chosen.contains(i)) continue;
    // Off the page; on it, counted from 10000 on; on it in a layer of its own, from 20000 on.
    for (final (add, layer) in const [(10000, false), (20000, true)]) {
      warming = add + i;
      trial.value = (c) {
        c.drawColor(const ui.Color(0xFFEEEEEE), ui.BlendMode.src);
        if (layer)
          c.saveLayer(null, ui.Paint()..color = const ui.Color(0x80000000));
        c.save();
        draw(c);
        c.restore();
        if (layer) c.restore();
      };
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    warming = i;
    final rec = ui.PictureRecorder();
    draw(ui.Canvas(rec));
    final picture = rec.endRecording(),
        one = picture.toImageSync(size.width.toInt(), size.height.toInt());
    final rec2 = ui.PictureRecorder();
    ui.Canvas(rec2).drawImage(one, ui.Offset.zero, ui.Paint());
    final p2 = rec2.endRecording(), pixel = p2.toImageSync(1, 1);
    await pixel.toByteData();
    pixel.dispose();
    p2.dispose();
    one.dispose();
    picture.dispose();
  }
  warming = -1;
  done = true;
}

Future<String> same() async {
  final out = <String>[];
  Future<List<int>> bytes(void Function(ui.Canvas c) draw) async {
    final r = ui.PictureRecorder();
    draw(ui.Canvas(r));
    final p = r.endRecording(), i = p.toImageSync(600, 400);
    return (await i.toByteData())!.buffer.asUint8List();
  }

  Future<void> tell(
    String what,
    void Function(ui.Canvas c) a,
    void Function(ui.Canvas c) b,
  ) async {
    final x = await bytes(a), y = await bytes(b);
    var n = 0, most = 0, strong = 0;
    for (var i = 0; i < x.length; i += 4) {
      var d = 0;
      for (var k = 0; k < 4; k++) {
        d = (x[i + k] - y[i + k]).abs() > d ? (x[i + k] - y[i + k]).abs() : d;
      }
      if (d > 0) n++;
      if (d > 25) strong++;
      if (d > most) most = d;
    }
    out.add('$what: $n px differ, most $most of 255, over a tenth $strong px');
  }

  const box = ui.Rect.fromLTWH(20, 20, 540, 340);
  final few = <(String, List<ui.Color>, List<double>)>[
    (
      '2 stops',
      const [ui.Color(0xFF102040), ui.Color(0xFFE0D0B0)],
      const [0, 1],
    ),
    (
      '2 stops, to clear',
      const [ui.Color(0xFF000000), ui.Color(0x00000000)],
      const [0, 1],
    ),
    (
      '3 stops',
      const [ui.Color(0xFFE02020), ui.Color(0xFF20E020), ui.Color(0xFF2020E0)],
      const [0, .35, 1],
    ),
    (
      '4 stops, faint',
      const [
        ui.Color(0x80E02020),
        ui.Color(0x4020E020),
        ui.Color(0xC02020E0),
        ui.Color(0x00FFFFFF),
      ],
      const [0, .3, .7, 1],
    ),
  ];
  for (final (name, colors, at) in few) {
    // As many as nine stops, each new one on the line between its neighbours.
    final c = [...colors], s = [...at];
    while (c.length < 9) {
      var w = 0;
      for (var i = 1; i < s.length - 1; i++) {
        if (s[i + 1] - s[i] > s[w + 1] - s[w]) w = i;
      }
      s.insert(w + 1, (s[w] + s[w + 1]) / 2);
      c.insert(w + 1, ui.Color.lerp(c[w], c[w + 1], .5)!);
    }
    ui.Paint paint(List<ui.Color> c, List<double> s) =>
        ui.Paint()
          ..shader = ui.Gradient.linear(box.topLeft, box.bottomRight, c, s);
    await tell(
      'gradient $name as 9',
      (v) => v.drawRect(box, paint(colors, at)),
      (v) => v.drawRect(box, paint(c, s)),
    );
  }
  for (final corner in [20.0, 52.0, 104.0]) {
    final r = ui.Radius.circular(corner);
    await tell(
      'cut round for superellipse, corner ${corner.toInt()} px',
      (v) => v
        ..clipRSuperellipse(ui.RSuperellipse.fromRectAndRadius(box, r))
        ..drawRect(box, ui.Paint()),
      (v) => v
        ..clipRRect(ui.RRect.fromRectAndRadius(box, r))
        ..drawRect(box, ui.Paint()),
    );
  }
  return out.join('; ');
}
