import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// White words on clear glass: where the page is bright the glass gets darker under them, in the page's own colours, so that they read at 4.5:1.
// Apple's own clear glass doesn't, and asks the app to dim what lies under it.
void main() {
  SceneBinding.instance;
  const size = Size(440, 120), clear = GlassKind.clear;
  double lum(List<int> c) =>
      Color.fromARGB(255, c[0], c[1], c[2]).computeLuminance();
  double ratio(double a, double b) =>
      (math.max(a, b) + .05) / (math.min(a, b) + .05);

  // Words that take up room and show nothing, so that the glass under them can be read.
  const no = '        ';
  final parts = <String, Widget Function(Color? color)>{
    'a tab bar': (color) => SizedBox(
      width: 400,
      child: GlassTabBar(
        kind: clear,
        index: 0,
        color: color,
        onChanged: (_) {},
        tabs: [
          for (final name in ['T', no, no, no]) GlassTab(label: name),
        ],
      ),
    ),
    'a strip': (color) => GlassTabBar.strip(
      kind: clear,
      index: 0,
      color: color,
      onChanged: (_) {},
      tabs: [
        for (final name in ['T', no, no]) GlassTab(label: name),
      ],
    ),
    'a group of buttons': (_) => GlassButtonGroup(
      kind: clear,
      items: [
        for (final _ in [1, 2])
          GlassBarItem(label: const Text(no), onPressed: () {}),
      ],
    ),
    'a button': (_) =>
        GlassButton(kind: clear, onPressed: () {}, child: const Text(no)),
    'a status': (_) => const GlassBarStatus(kind: clear, child: Text(no)),
    'a search field': (_) => const SizedBox(
      width: 300,
      child: GlassSearchField(kind: clear, hintText: no),
    ),
    'pieces of a group': (_) => GlassGroup(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (final _ in [1, 2])
            GlassButton(kind: clear, onPressed: () {}, child: const Text(no)),
        ],
      ),
    ),
  };

  Future<Seen> show(
    WidgetTester t,
    Widget part, {
    ImageProvider? photo,
    Color page = const Color(0xFFFFFFFF),
    Brightness brightness = Brightness.dark,
  }) async {
    await t.pumpWidget(
      stage(
        Stack(
          alignment: Alignment.center,
          children: [
            if (photo != null)
              Positioned.fill(
                child: Image(image: photo, fit: BoxFit.cover),
              ),
            part,
          ],
        ),
        color: page,
        brightness: brightness,
        size: size,
      ),
    );
    if (photo != null) {
      await t.runAsync(
        () => precacheImage(photo, t.element(find.byType(Image))),
      );
    }
    await t.pumpAndSettle();
    return see(t);
  }

  for (final photo in ['meadow', 'cliffs', 'night', '']) {
    testWidgets(
      'white words read at 4.5:1 on every part of clear glass over ${photo.isEmpty ? 'a white page' : 'a photo of $photo'}',
      (t) async {
        await ready(t, size: size);
        final image = photo.isEmpty
            ? null
            : MemoryImage(File('example/assets/$photo.jpg').readAsBytesSync());
        for (final MapEntry(key: name, value: part) in parts.entries) {
          final seen = await show(t, part(null), photo: image);
          for (final e in find.text(no).evaluate()) {
            final o = e.renderObject! as RenderBox,
                box = MatrixUtils.transformRect(
                  o.getTransformTo(null),
                  Offset.zero & o.size,
                );
            var most = 0.0;
            for (var y = box.top.ceil(); y < box.bottom.floor(); y++) {
              for (var x = box.left.ceil(); x < box.right.floor(); x++) {
                most = math.max(most, lum(seen.colour(Offset(x + .5, y + .5))));
              }
            }
            expect(ratio(1, most), greaterThanOrEqualTo(4.5), reason: name);
          }
        }
      },
    );

    testWidgets(
      'the chosen tab reads at 4.5:1 on its mark on clear glass over ${photo.isEmpty ? 'a white page' : 'a photo of $photo'}',
      (t) async {
        await ready(t, size: size);
        final image = photo.isEmpty
            ? null
            : MemoryImage(File('example/assets/$photo.jpg').readAsBytesSync());
        for (final name in ['a tab bar', 'a strip']) {
          final seen = await show(t, parts[name]!(null), photo: image),
              // The same with the chosen name drawn clear: the mark it lies on.
              under = await show(
                t,
                parts[name]!(const Color(0x00000000)),
                photo: image,
              ),
              line = t.getRect(find.text('T').first),
              // The test's font fills a square of its size in the middle of a line 1.2 times as high.
              box = Rect.fromCenter(
                center: line.center,
                width: line.width - 2,
                height: line.height / 1.2 - 2,
              );
          var least = double.infinity;
          for (var y = box.top.ceil(); y < box.bottom.floor(); y++) {
            for (var x = box.left.ceil(); x < box.right.floor(); x++) {
              final p = Offset(x + .5, y + .5);
              least = math.min(
                least,
                ratio(lum(seen.colour(p)), lum(under.colour(p))),
              );
            }
          }
          expect(least, greaterThanOrEqualTo(4.5), reason: name);
        }
      },
    );
  }

  testWidgets(
    'clear glass stays as it is under white words over a dark page, under black ones, and with nothing on it',
    (t) async {
      await ready(t, size: size);
      Widget glass(Widget? child, [Brightness? b]) => Glass(
        kind: clear,
        brightness: b,
        child: SizedBox(width: 200, height: 48, child: Center(child: child)),
      );
      const words = Text(no);
      Future<double> tone(Widget part, Color page, Brightness b) async =>
          (await show(
            t,
            part,
            page: page,
            brightness: b,
          )).at(const Offset(220, 60));
      const white = Color(0xFFFFFFFF), dark = Color(0xFF303030);
      // A dark page: no darker for the words on it.
      expect(
        await tone(glass(words), dark, Brightness.dark),
        await tone(glass(null), dark, Brightness.dark),
      );
      // A bright one: only white words darken it.
      final bare = await tone(glass(null), white, Brightness.dark);
      expect(await tone(glass(words), white, Brightness.light), bare);
      expect(
        await tone(glass(words), white, Brightness.dark),
        lessThan(bare - 100),
      );
      // A symbol painted all over the glass takes the glass's own brightness for its colour.
      const symbol = CustomPaint(painter: _Dot(), size: Size(200, 48));
      expect(await tone(glass(symbol), white, Brightness.light), bare);
      expect(
        await tone(glass(symbol), white, Brightness.dark),
        lessThan(bare - 100),
      );
      // An app's own white words on light glass count as white.
      expect(
        await tone(
          glass(const Text(no, style: TextStyle(color: white))),
          white,
          Brightness.light,
        ),
        lessThan(bare - 100),
      );
    },
  );

  testWidgets(
    'the darkening keeps the colours of the page, and what is bright stays lighter than what is round it',
    (t) async {
      await ready(t, size: size);
      Widget pane(Widget? page) => Stack(
        alignment: Alignment.center,
        children: [
          ?page,
          const Glass(
            kind: clear,
            child: SizedBox(
              width: 300,
              height: 80,
              child: Center(child: Text(no)),
            ),
          ),
        ],
      );
      const middle = Offset(220, 60);
      const blue = Color(0xFF7FA6D8);
      for (final color in const [
        blue,
        Color(0xFFFFC81E),
        Color(0xFFE04030),
        Color(0xFF60C060),
        Color(0xFFFFFFFF),
      ]) {
        final seen = (await show(t, pane(null), page: color)).colour(middle),
            page = [color.r * 255, color.g * 255, color.b * 255],
            by = seen.reduce((a, b) => a + b) / page.reduce((a, b) => a + b);
        expect(by, lessThan(.9), reason: '$color');
        for (var i = 0; i < 3; i++) {
          expect(
            seen[i],
            closeTo(by * page[i], 2),
            reason: '$color as $seen, evenly by $by',
          );
        }
      }
      // A little snow under a blue sky.
      final seen = await show(
        t,
        pane(
          const ColoredBox(
            color: Color(0xFFFFFFFF),
            child: SizedBox.square(dimension: 10),
          ),
        ),
        page: blue,
      );
      expect(seen.at(middle), greaterThan(seen.at(const Offset(120, 60)) + 6));
      expect(ratio(1, lum(seen.colour(middle))), greaterThanOrEqualTo(4.5));
    },
  );

  testWidgets(
    'on its way from light to dark over a white page it darkens evenly, and back',
    (t) async {
      await ready(t, size: size);
      Future<List<double>> way(Brightness from, Brightness to) async {
        Widget bar(Brightness b) => stage(
          SizedBox(width: 400, child: parts['a tab bar']!(null)),
          color: const Color(0xFFFFFFFF),
          brightness: b,
          size: size,
        );
        await t.pumpWidget(bar(from));
        await t.pumpAndSettle();
        // Beside the names, where the glass lies bare.
        double tone(Seen seen) => seen.at(const Offset(150, 38));
        final tones = [tone(await see(t))];
        await t.pumpWidget(bar(to));
        for (var i = 0; i < 40; i++) {
          tones.add(tone(await see(t)));
        }
        return tones;
      }

      for (final (from, to) in [
        (Brightness.light, Brightness.dark),
        (Brightness.dark, Brightness.light),
      ]) {
        final tones = await way(from, to), name = '${from.name} to ${to.name}';
        expect(
          (tones.first - tones.last).abs(),
          greaterThan(100),
          reason: name,
        );
        for (var i = 1; i < tones.length; i++) {
          expect(
            (tones[i] - tones[i - 1]).abs(),
            lessThan(20),
            reason: '$name, frame $i: $tones',
          );
        }
      }
    },
  );
}

class _Dot extends CustomPainter {
  const _Dot();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    const Offset(10, 10),
    4,
    Paint()..color = const Color(0xFFFFFFFF),
  );

  @override
  bool shouldRepaint(_Dot oldDelegate) => false;
}
