// A browser's quick gradients look as Flutter's: each kind, past its ends, turned, in
// both reading directions; and what they can't draw is left to Flutter.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _box = Rect.fromLTWH(12, 8, 150, 84);

const _sky = [Color(0xFF16324F), Color(0xFFDCE9F2)];
const _veil = [Color(0xD9FFFFFF), Color(0x00FFFFFF)];
const _gel = [Color(0xFF7BE0B8), Color(0xFF17A673), Color(0xFF0C6B4A)];
const _chrome = [
  Color(0xFFF4F6F8),
  Color(0xFFB8C0C8),
  Color(0xFF5E666E),
  Color(0xFFDDE2E6),
  Color(0xFF8A929A),
  Color(0xFFFFFFFF),
  Color(0xFF6E767E),
  Color(0xFFC8CED4),
];

// How far the two pictures lie apart: the largest step of 255, and the share of
// steps over 1.
Future<(int, double)> _between(
  Gradient a,
  Gradient b,
  TextDirection way, [
  Rect box = _box,
]) async {
  Future<List<int>> show(Gradient gradient) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(2)
      ..drawRect(
        box,
        Paint()..shader = gradient.createShader(box, textDirection: way),
      );
    final picture = recorder.endRecording();
    final image = await picture.toImage(350, 200);
    picture.dispose();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  final one = await show(a), other = await show(b);
  var largest = 0, over = 0;
  for (var i = 0; i < one.length; i++) {
    final step = (one[i] - other[i]).abs();
    largest = math.max(largest, step);
    if (step > 1) over++;
  }
  return (largest, over / one.length);
}

void main() {
  late final ui.FragmentProgram program;
  setUpAll(() async {
    program = await ui.FragmentProgram.fromAsset('shaders/gradient.frag');
  });
  setUp(() => RawGradient.debugUse(program));
  tearDown(() => RawGradient.debugUse(null));

  // Each beside Flutter's of the same arguments.
  final pairs = <String, (Gradient, Gradient)>{
    'two colours down': (
      const RawLinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _sky,
      ),
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _sky,
      ),
    ),
    'a veil from the start, in reading direction': (
      const RawLinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.bottomEnd,
        colors: _veil,
      ),
      const LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.bottomEnd,
        colors: _veil,
      ),
    ),
    'three stretches within its line': (
      const RawLinearGradient(colors: _gel, stops: [.1, .35, .8]),
      const LinearGradient(colors: _gel, stops: [.1, .35, .8]),
    ),
    'eight colours, turned': (
      const RawLinearGradient(colors: _chrome, transform: GradientRotation(.6)),
      const LinearGradient(colors: _chrome, transform: GradientRotation(.6)),
    ),
    'as many colours as it takes': (
      const RawLinearGradient(colors: [..._chrome, ..._gel, Color(0xFF16324F)]),
      const LinearGradient(colors: [..._chrome, ..._gel, Color(0xFF16324F)]),
    ),
    'there and back': (
      const RawLinearGradient(
        end: Alignment(-.2, .1),
        colors: _gel,
        tileMode: TileMode.mirror,
      ),
      const LinearGradient(
        end: Alignment(-.2, .1),
        colors: _gel,
        tileMode: TileMode.mirror,
      ),
    ),
    'round a point': (
      const RawRadialGradient(center: Alignment(-.4, -.3), colors: _gel),
      const RadialGradient(center: Alignment(-.4, -.3), colors: _gel),
    ),
    'round a point, its light off the middle': (
      const RawRadialGradient(
        radius: .9,
        focal: Alignment(-.3, -.5),
        colors: _chrome,
      ),
      const RadialGradient(
        radius: .9,
        focal: Alignment(-.3, -.5),
        colors: _chrome,
      ),
    ),
    'rings, there and back': (
      const RawRadialGradient(
        radius: .2,
        colors: _sky,
        tileMode: TileMode.mirror,
      ),
      const RadialGradient(radius: .2, colors: _sky, tileMode: TileMode.mirror),
    ),
    'round in a circle': (
      const RawSweepGradient(colors: [..._gel, Color(0xFF7BE0B8)]),
      const SweepGradient(colors: [..._gel, Color(0xFF7BE0B8)]),
    ),
    'a part of a circle, turned': (
      const RawSweepGradient(
        endAngle: 2,
        colors: _veil,
        transform: GradientRotation(-math.pi / 2),
      ),
      const SweepGradient(
        endAngle: 2,
        colors: _veil,
        transform: GradientRotation(-math.pi / 2),
      ),
    ),
  };
  for (final MapEntry(key: name, value: (own, flutters)) in pairs.entries) {
    for (final way in TextDirection.values) {
      testWidgets('$name, ${way.name}: as Flutter draws it', (tester) async {
        await tester.runAsync(() async {
          expect(
            own.createShader(_box, textDirection: way),
            isA<ui.FragmentShader>(),
          );
          final (largest, over) = await _between(own, flutters, way);
          expect(over, lessThan(.005), reason: 'by $largest at most');
        });
      });
    }
  }

  // Where one colour ends and the first follows at once, an edge may lie a pixel off.
  testWidgets('stripes: as Flutter draws them, but for their edges', (
    tester,
  ) async {
    const end = Alignment(-.8, -.6);
    await tester.runAsync(() async {
      final (_, over) = await _between(
        const RawLinearGradient(
          end: end,
          colors: [Color(0xFFB03A2E), Color(0xFFB03A2E), Color(0xFFF4ECD8)],
          stops: [0, .5, .5],
          tileMode: TileMode.repeated,
        ),
        const LinearGradient(
          end: end,
          colors: [Color(0xFFB03A2E), Color(0xFFB03A2E), Color(0xFFF4ECD8)],
          stops: [0, .5, .5],
          tileMode: TileMode.repeated,
        ),
        TextDirection.ltr,
      );
      expect(over, lessThan(.05));
    });
  });

  test("what it can't draw is Flutter's own", () {
    final flutters = isNot(isA<ui.FragmentShader>());
    for (final gradient in [
      const RawLinearGradient(colors: [..._chrome, ..._gel, ..._sky]),
      const RawLinearGradient(colors: _sky, tileMode: TileMode.decal),
      const RawRadialGradient(
        colors: _sky,
        focal: Alignment(9, 0),
        focalRadius: .1,
      ),
    ]) {
      expect(gradient.createShader(_box), flutters);
    }
  });

  test("everywhere but in a browser they are Flutter's own", () {
    RawGradient.debugUse(null);
    for (final Gradient gradient in const [
      RawLinearGradient(colors: _sky),
      RawRadialGradient(colors: _sky),
      RawSweepGradient(colors: _sky),
    ]) {
      expect(gradient.createShader(_box), isNot(isA<ui.FragmentShader>()));
    }
  });

  // The web doesn't free what a shader takes.
  test('a gradient drawn again is the same one', () {
    ui.Shader made(double foot) =>
        RawGradient.linear(Offset.zero, Offset(0, foot), _sky);
    expect(made(48), same(made(48)));
    expect(made(48), isNot(same(made(49))));

    // One that runs to and fro at right angles to its line is the same one too.
    RawGradient.debugUse(program);
    const down = RawLinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: _sky,
    );
    for (var x = 0.0; x < 200; x += .7) {
      down.createShader(Rect.fromLTWH(x, 12.3, 40 + x, 31.7));
    }
    expect(RawGradient.debugCount, 1);
  });

  testWidgets('a page that scrolls has only so many, which look the same', (
    tester,
  ) async {
    final some = pairs.entries.where((e) => !e.key.contains('turned'));
    for (final MapEntry(key: name, value: (own, flutters)) in some) {
      RawGradient.debugUse(program);
      // 40 pixels high, at 20,000 places.
      for (var y = -40.0; y < 100; y += .007) {
        own.createShader(
          Rect.fromLTWH(12, y, 150, 40),
          textDirection: TextDirection.ltr,
        );
      }
      expect(RawGradient.debugCount, lessThan(5000), reason: name);
      await tester.runAsync(() async {
        for (final y in [8.06, 11.44, 19.32]) {
          final (largest, over) = await _between(
            own,
            flutters,
            TextDirection.ltr,
            Rect.fromLTWH(12.3, y, 150, 40),
          );
          expect(over, lessThan(.03), reason: '$name by $largest at most');
        }
      });
    }
  });

  test('half way from one to another it is still a quick one', () {
    const line = RawLinearGradient(colors: _sky);
    const point = RawRadialGradient(colors: _sky);
    const turn = RawSweepGradient(colors: _sky);
    expect(
      Gradient.lerp(line, const RawLinearGradient(colors: _veil), .5),
      isA<RawLinearGradient>(),
    );
    expect(
      Gradient.lerp(point, const RawRadialGradient(colors: _veil), .5),
      isA<RawRadialGradient>(),
    );
    expect(
      Gradient.lerp(turn, const RawSweepGradient(colors: _veil), .5),
      isA<RawSweepGradient>(),
    );
    expect(Gradient.lerp(null, line, .5), isA<RawLinearGradient>());
    expect(line.withOpacity(.5), isA<RawLinearGradient>());
    expect(point.scale(.5), isA<RawRadialGradient>());
  });

  testWidgets('an app with nothing to wait for shows at once', (tester) async {
    const app = SizedBox(key: Key('app'));
    await tester.pumpWidget(const RawGradientHost(child: app));
    expect(find.byKey(const Key('app')), findsOneWidget);
  });
}
