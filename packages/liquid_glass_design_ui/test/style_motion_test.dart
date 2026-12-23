import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassLayer;
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPlaces;

import 'scene.dart';

const _frame = Duration(microseconds: 8333);
const _tabs = ['Today', 'Tasks', 'Projects', 'Time', 'Settings'];

class _Bar extends StatefulWidget {
  const _Bar({super.key});

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  int index = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 370,
    child: GlassTabBar(
      index: index,
      onChanged: (i) => setState(() => index = i),
      tabs: [
        for (final name in _tabs)
          GlassTab(label: name, icon: const SizedBox.square(dimension: 22)),
      ],
    ),
  );
}

// Every frame of a tap from Today to Time and of a pull from Today past the end of the bar, let go there: where the panes are, and where
// the lens is along the bar, with the places' middles and their pitch.
Future<
  ({
    List<List<Rect>> panes,
    List<double> lens,
    List<double> middles,
    double pitch,
  })
>
_film(WidgetTester t, GlassStyle style) async {
  const size = Size(402, 560);
  await ready(t, size: size);
  await t.pumpWidget(
    stage(
      _Bar(key: UniqueKey()),
      style: style,
      size: size,
    ),
  );
  await t.pump(const Duration(seconds: 1));
  final panes = <List<Rect>>[], lens = <double>[];
  final motion = t.widget<LensPlaces>(find.byType(LensPlaces)).motion,
      room = motion.room!;
  void frame() {
    panes.add([for (final p in t.layers.whereType<GlassLayer>()) p.rect]);
    lens.add(motion.rect.center.dx);
  }

  Future<void> frames(int n) async {
    for (var i = 0; i < n; i++) {
      await t.pump(_frame);
      frame();
    }
  }

  frame();
  final tap = await t.startGesture(t.getCenter(find.text('Time').first));
  await frames(7);
  await tap.up();
  await frames(150);
  final from = t.getCenter(find.text('Time').first),
      bar = t.getRect(find.byType(GlassTabBar)),
      to = Offset(bar.right + 50, from.dy);
  final pull = await t.startGesture(from);
  await frames(18);
  for (var i = 1; i <= 40; i++) {
    await pull.moveTo(Offset.lerp(from, to, i / 40)!);
    await frames(1);
  }
  await frames(12);
  await pull.up();
  await frames(150);
  return (
    panes: panes,
    lens: lens,
    middles: [for (var i = 0; i < room.count; i++) room.middle(i)],
    pitch: room.pitch,
  );
}

double _moved(List<List<Rect>> panes) {
  var most = 0.0;
  for (final frame in panes) {
    expect(frame.length, panes.first.length);
    for (var i = 0; i < frame.length; i++) {
      final a = frame[i], b = panes.first[i];
      for (final d in [
        a.left - b.left,
        a.top - b.top,
        a.right - b.right,
        a.bottom - b.bottom,
      ]) {
        if (d.abs() > most) most = d.abs();
      }
    }
  }
  return most;
}

void main() {
  for (final (name, style) in [
    ('ice', GlassStyle.ice),
    ('crystal', GlassStyle.crystal),
  ]) {
    testWidgets(
      '$name: the bar keeps its place and size in every frame of a tap and of a pull, and its lens never swings past its place',
      (t) async {
        final film = await _film(t, style);
        expect(_moved(film.panes), lessThan(.01), reason: 'the pane is hard');
        // The tap goes to Time from the left without passing it.
        final time = film.middles[3];
        expect(
          film.lens.take(158).reduce((a, b) => a > b ? a : b),
          lessThanOrEqualTo(time + .01),
        );
      },
    );
  }

  testWidgets(
    "soap bubble: the bar moves no more than Default's, and the lens goes past its place at most a tenth of a tab",
    (t) async {
      final standard = _moved((await _film(t, GlassStyle.standard)).panes);
      for (final (name, style, most) in [
        ('soap bubble', GlassStyle.soapBubble, .1),
      ]) {
        final film = await _film(t, style);
        expect(
          _moved(film.panes),
          lessThanOrEqualTo(standard + .01),
          reason: name,
        );
        final time = film.middles[3],
            past = film.lens.take(158).reduce((a, b) => a > b ? a : b) - time;
        expect(past / film.pitch, lessThanOrEqualTo(most + .02), reason: name);
      }
    },
  );
}
