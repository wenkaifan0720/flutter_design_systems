import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/page.dart' show PaneLayer;

import 'scene.dart';

const _dark = Color(0xFF1B4965),
    _blue = Color(0xFF5FA8D3),
    _light = Color(0xFFCAE9FF),
    _red = Color(0xFFBC4B51);
const _grey = Color(0xFF808080);

// Bands of colour from the picture's left edge, the last to its right edge.
class _Bands extends CustomPainter {
  _Bands(this.bands);
  final List<(double, Color)> bands;

  @override
  void paint(Canvas canvas, Size size) {
    var x = 0.0;
    for (final (i, (w, c)) in bands.indexed) {
      final r = i == bands.length - 1 ? size.width : x + w;
      canvas.drawRect(Rect.fromLTRB(x, 0, r, size.height), Paint()..color = c);
      x = r;
    }
  }

  @override
  bool shouldRepaint(_Bands old) => old.bands != bands;
}

Widget _picture(List<(double, Color)> bands, {double height = 120}) => SizedBox(
  height: height,
  child: CustomPaint(painter: _Bands(bands)),
);

const _standard = [(40.0, _dark), (40.0, _blue), (40.0, _light), (0.0, _red)];

// [child] at the top of a page of [width] whose padding is [pad], as a split view gives its page beside the sidebar.
Widget _page(
  Widget child, {
  EdgeInsets pad = const EdgeInsets.only(left: 200),
  double width = 640,
  bool scope = true,
}) {
  final page = MediaQuery(
    data: MediaQueryData(size: Size(width, 300), padding: pad),
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
  );
  return scope
      ? stage(page, size: const Size(640, 300))
      : Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(color: _grey, child: page),
        );
}

double _apart(List<int> a, Color b) => [
  for (final (i, v) in [b.r, b.g, b.b].indexed) (a[i] - v * 255).abs(),
].reduce(math.max);

// How many points it takes, out from [from] along a row at [y], for a colour to go from a tenth to nine tenths of the way between [near]
// and [far].
double _width(
  Seen s,
  double from,
  double y,
  Color near,
  Color far, {
  required double step,
}) {
  double share(double x) {
    final c = s.colour(Offset(x, y));
    final n = [near.r, near.g, near.b], f = [far.r, far.g, far.b];
    var i = 0, most = 0.0;
    for (var k = 0; k < 3; k++) {
      if ((f[k] - n[k]).abs() > most) (most, i) = ((f[k] - n[k]).abs(), k);
    }
    return ((c[i] / 255 - n[i]) / (f[i] - n[i])).clamp(0.0, 1.0);
  }

  double? a, b;
  for (var x = from; x >= 0 && x < s.width; x += step) {
    final v = share(x);
    if (a == null && v >= .1) a = x;
    if (v >= .9) {
      b = x;
      break;
    }
  }
  return a == null || b == null ? double.infinity : (b - a).abs();
}

class _Counted extends StatefulWidget {
  const _Counted({super.key, required this.child});
  final Widget child;
  static int made = 0;
  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    _Counted.made++;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

void main() {
  SceneBinding.instance;

  testWidgets(
    'beside a sidebar the strip holds the picture mirrored about its edge, sharp there and more blurred further out',
    (t) async {
      await ready(t, size: const Size(640, 300));
      await t.pumpWidget(
        _page(GlassBackgroundExtension(child: _picture(_standard))),
      );
      final s = await see(t);
      // The picture from 200, laid out beside the padding.
      expect(t.getTopLeft(find.byType(CustomPaint).last), const Offset(200, 0));
      for (final (x, want) in [
        (199.0, _dark),
        (172.0, _dark),
        (140.0, _blue),
        (100.0, _light),
        (10.0, _red),
      ]) {
        expect(
          _apart(s.colour(Offset(x, 60)), want),
          lessThan(26),
          reason: 'at $x: ${s.colour(Offset(x, 60))}',
        );
      }
      // The edge between the dark and the blue, 40 out, against that between the light and the red, 120 out.
      final near = _width(s, 175, 60, _dark, _blue, step: -.5),
          far = _width(s, 100, 60, _light, _red, step: -.5);
      expect(near, inInclusiveRange(4, 16));
      expect(far, greaterThan(near + 8));
    },
  );

  testWidgets(
    'with no padding at its sides it is the picture alone, with no layer of its own',
    (t) async {
      await ready(t, size: const Size(640, 300));
      await t.pumpWidget(
        _page(
          GlassBackgroundExtension(child: _picture(_standard)),
          pad: EdgeInsets.zero,
        ),
      );
      await t.pump();
      expect(t.getTopLeft(find.byType(CustomPaint).last), Offset.zero);
      expect(t.layers.whereType<PaneLayer>(), isEmpty);
      // Only the sides it fills count: here the left is the page's, kept.
      await t.pumpWidget(
        _page(
          GlassBackgroundExtension(left: false, child: _picture(_standard)),
        ),
      );
      await t.pump();
      expect(t.getTopLeft(find.byType(CustomPaint).last), Offset.zero);
      expect(t.layers.whereType<PaneLayer>(), isEmpty);
    },
  );

  testWidgets(
    'the picture is built once: the sidebar coming and going keeps its state',
    (t) async {
      await ready(t, size: const Size(640, 300));
      final key = GlobalKey();
      _Counted.made = 0;
      Widget page(double left) => _page(
        GlassBackgroundExtension(
          child: _Counted(key: key, child: _picture(_standard)),
        ),
        pad: EdgeInsets.only(left: left),
      );
      await t.pumpWidget(page(0));
      final first = key.currentState;
      for (final left in [200.0, 0.0, 120.0, 200.0]) {
        await t.pumpWidget(page(left));
        expect(t.getTopLeft(find.byType(CustomPaint).last), Offset(left, 0));
      }
      expect(_Counted.made, 1);
      expect(key.currentState, same(first));
      expect(find.byType(_Counted), findsOneWidget);
    },
  );

  testWidgets('taps and a screen reader find the picture alone', (t) async {
    await ready(t, size: const Size(640, 300));
    final handle = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(
      _page(
        GlassBackgroundExtension(
          child: Semantics(
            label: 'Coast',
            image: true,
            child: GestureDetector(
              onTap: () => taps++,
              child: _picture(_standard),
            ),
          ),
        ),
      ),
    );
    await t.tapAt(const Offset(100, 60));
    expect(taps, 0);
    await t.tapAt(const Offset(300, 60));
    expect(taps, 1);
    expect(find.bySemanticsLabel('Coast'), findsOneWidget);
    expect(t.getSemantics(find.bySemanticsLabel('Coast')).rect.left, 0);
    expect(t.getRect(find.bySemanticsLabel('Coast')).left, 200);
    handle.dispose();
  });

  testWidgets(
    'padding on the right, as an inspector or a sidebar right to left gives: the strip at the right',
    (t) async {
      await ready(t, size: const Size(640, 300));
      await t.pumpWidget(
        _page(
          GlassBackgroundExtension(
            child: _picture(const [(400.0, _blue), (0.0, _dark)]),
          ),
          pad: const EdgeInsets.only(right: 160),
        ),
      );
      final s = await see(t);
      expect(t.getTopLeft(find.byType(CustomPaint).last), Offset.zero);
      expect(_apart(s.colour(const Offset(482, 60)), _dark), lessThan(26));
      expect(_apart(s.colour(const Offset(630, 60)), _blue), lessThan(40));
    },
  );

  testWidgets(
    'a picture narrower than the strip: past its mirror its far edge goes on',
    (t) async {
      await ready(t, size: const Size(640, 300));
      await t.pumpWidget(
        _page(
          GlassBackgroundExtension(
            child: _picture(const [(50.0, _dark), (0.0, _red)]),
          ),
          pad: const EdgeInsets.only(left: 400),
          width: 500,
        ),
      );
      final s = await see(t);
      expect(t.getSize(find.byType(CustomPaint).last).width, 100);
      expect(_apart(s.colour(const Offset(396, 60)), _dark), lessThan(26));
      for (final x in [320.0, 200.0, 20.0]) {
        expect(
          _apart(s.colour(Offset(x, 60)), _red),
          lessThan(26),
          reason: 'at $x: ${s.colour(Offset(x, 60))}',
        );
      }
    },
  );

  testWidgets(
    'a picture that changes shows so in the strip in the same frame',
    (t) async {
      await ready(t, size: const Size(640, 300));
      var bands = _standard;
      late StateSetter set;
      await t.pumpWidget(
        _page(
          StatefulBuilder(
            builder: (context, s) {
              set = s;
              return GlassBackgroundExtension(child: _picture(bands));
            },
          ),
        ),
      );
      await see(t);
      const green = Color(0xFF2E7D32);
      set(() => bands = [(40.0, green), ..._standard.skip(1)]);
      final s = await see(t);
      expect(_apart(s.colour(const Offset(196, 60)), green), lessThan(26));
    },
  );

  testWidgets('glass over the strip sees the copy, as a sidebar does', (
    t,
  ) async {
    await ready(t, size: const Size(640, 300));
    Widget page(bool on) => _page(
      Stack(
        fit: StackFit.passthrough,
        children: [
          on
              ? GlassBackgroundExtension(child: _picture(_standard))
              : Padding(
                  padding: const EdgeInsets.only(left: 200),
                  child: _picture(_standard),
                ),
          const Positioned(
            left: 8,
            top: 8,
            width: 184,
            height: 104,
            child: Glass(child: SizedBox.expand()),
          ),
        ],
      ),
    );
    await t.pumpWidget(page(false));
    final without = await see(t);
    await t.pumpWidget(page(true));
    final withCopy = await see(t);
    // Over the copy of the dark band the glass is darker than over the page's grey.
    expect(
      withCopy.at(const Offset(170, 60)),
      lessThan(without.at(const Offset(170, 60)) - 12),
    );
  });

  testWidgets(
    'in a page that fades, the strip fades with the picture: never empty or black',
    (t) async {
      await ready(t, size: const Size(640, 300));
      await t.pumpWidget(
        _page(
          Opacity(
            opacity: .5,
            child: GlassBackgroundExtension(child: _picture(_standard)),
          ),
        ),
      );
      final s = await see(t);
      final picture = s.colour(const Offset(202, 60)),
          copy = s.colour(const Offset(198, 60));
      for (var k = 0; k < 3; k++) {
        expect(
          (picture[k] - copy[k]).abs(),
          lessThan(8),
          reason: 'picture $picture, copy $copy',
        );
      }
    },
  );

  for (final dpr in [1.0, 2.0, 3.0, 1.75]) {
    testWidgets(
      'no line at the seam at ${dpr}x, on a padding of a fraction of a point',
      (t) async {
        await ready(t, size: const Size(640, 300));
        t.view
          ..devicePixelRatio = dpr
          ..physicalSize = Size(640 * dpr, 300 * dpr);
        await t.pumpWidget(
          _page(
            GlassBackgroundExtension(child: _picture(_standard)),
            pad: const EdgeInsets.only(left: 200.37),
          ),
        );
        final s = await see(t);
        final seam = (200.37 * dpr).round();
        for (var x = seam - 3; x <= seam + 3; x++) {
          expect(
            _apart(s.colour(Offset(x.toDouble(), 60 * dpr)), _dark),
            lessThan(14),
            reason:
                'device pixel $x: ${s.colour(Offset(x.toDouble(), 60 * dpr))}',
          );
        }
      },
    );
  }

  testWidgets(
    'without the glass scope: the page there mirrored into the strip and blurred',
    (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(640, 300);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        _page(
          GlassBackgroundExtension(child: _picture(_standard)),
          scope: false,
        ),
      );
      final s = await see(t);
      expect(_apart(s.colour(const Offset(196, 60)), _dark), lessThan(30));
      expect(_apart(s.colour(const Offset(10, 60)), _red), lessThan(40));
    },
  );
}
