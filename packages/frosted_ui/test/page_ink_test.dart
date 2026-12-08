// Words straight on the page take the ink of the backdrop they stand on
// (FrostedPageForeground): over the night sky by day the night's light ink, over a
// light picture by night the day's dark ink. Words on glass, and on a plate
// that carries them, keep the theme's own. The first two tests failed on the
// drawing before the page's ink followed its backdrop: the day's dark ink
// stood on the night sky, the night's light ink on the light picture. The
// API an app's own words read is in page_ink_api_test.dart.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

class _Words extends StatelessWidget {
  const _Words();

  @override
  Widget build(BuildContext context) => FrostedScaffold(
    topBar: const FrostedAppBar(title: Text('Trips')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FrostedTextField(
          labelText: 'Where to',
          hintText: 'A city or a place',
          onChanged: (_) {},
        ),
        FrostedTabBar(
          tabs: const [Text('Upcoming'), Text('Past'), Text('Saved')],
          selectedIndex: 1,
          onChanged: (_) {},
        ),
        const FrostedSectionHeader(Text('Nearby')),
      ],
    ),
  );
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

typedef _Read = ({Color ink, double contrast});

/// Each word's ink and its contrast against what is drawn behind it: the
/// median of the pixels in its box farthest from its ink.
Future<Map<String, _Read>> _read(WidgetTester tester) async {
  final app = tester.element(find.byType(WidgetsApp).first);
  final image = (await tester.runAsync(() => captureImage(app)))!;
  final data = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawStraightRgba),
  ))!;
  final w = image.width, h = image.height;
  image.dispose();
  var boundary = app.renderObject!;
  while (!boundary.isRepaintBoundary) {
    boundary = boundary.parent!;
  }
  final out = <String, _Read>{};
  for (final e in tester.allElements) {
    if (e is! RenderObjectElement) continue;
    final r = e.renderObject;
    if (r is! RenderParagraph || !r.attached || !r.hasSize) continue;
    final text = r.text.toPlainText().trim();
    if (text.isEmpty || out.containsKey(text)) continue;
    Color? ink;
    r.text.visitChildren((s) {
      ink = s.style?.color;
      return ink == null;
    });
    ink ??= DefaultTextStyle.of(e).style.color;
    if (ink == null) continue;
    final box = MatrixUtils.transformRect(
      r.getTransformTo(boundary),
      Offset.zero & r.size,
    ).inflate(2);
    final pts = <Color>[
      for (
        var y = math.max(0, box.top.floor());
        y < math.min(h, box.bottom.ceil());
        y++
      )
        for (
          var x = math.max(0, box.left.floor());
          x < math.min(w, box.right.ceil());
          x++
        )
          Color.fromARGB(
            255,
            data.getUint8((y * w + x) * 4),
            data.getUint8((y * w + x) * 4 + 1),
            data.getUint8((y * w + x) * 4 + 2),
          ),
    ];
    final solid = ink!.withValues(alpha: 1);
    double d(Color c) =>
        (c.r - solid.r).abs() + (c.g - solid.g).abs() + (c.b - solid.b).abs();
    pts.sort((a, b) => d(b).compareTo(d(a)));
    final far = pts.take(math.max(1, (pts.length * .4).round())).toList();
    double med(double Function(Color) f) {
      final v = far.map(f).toList()..sort();
      return v[v.length ~/ 2];
    }

    final ground = Color.from(
      alpha: 1,
      red: med((c) => c.r),
      green: med((c) => c.g),
      blue: med((c) => c.b),
    );
    out[text] = (
      ink: ink!,
      contrast: _contrast(Color.alphaBlend(ink!, ground), ground),
    );
  }
  return out;
}

Future<Map<String, _Read>> _show(
  WidgetTester tester, {
  required FrostedBackdrop backdrop,
  required Brightness brightness,
  ImageProvider? picture,
}) async {
  tester.view.physicalSize = const Size(390, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: FrostedThemeData.opal(Brightness.light)
          .copyWith(backdrop: backdrop),
      darkTheme: FrostedThemeData.opal(Brightness.dark)
          .copyWith(backdrop: backdrop),
      brightness: brightness,
      home: const _Words(),
    ),
  );
  if (picture != null) {
    final context = tester.element(find.byType(_Words));
    await tester.runAsync(() => precacheImage(picture, context));
    await tester.pump();
    // The page measures the picture once it is decoded.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
  }
  await tester.pumpAndSettle();
  return _read(tester);
}

Future<MemoryImage> _lightPicture(WidgetTester tester) async {
  final bytes = await tester.runAsync(() async {
    const size = Size(390, 600);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7F1E6), Color(0xFFE4EDF8), Color(0xFFF4E4EC)],
        ).createShader(Offset.zero & size),
    );
    final drawn = recorder.endRecording();
    final image = await drawn.toImage(390, 600);
    drawn.dispose();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return png!.buffer.asUint8List();
  });
  return MemoryImage(bytes!);
}

void main() {
  const pageWords = ['Upcoming', 'Saved', 'Where to', 'Nearby'];

  testWidgets(
    "over the night sky by day, the page's words take the night's ink",
    (tester) async {
      final night = await _show(
        tester,
        backdrop: const FrostedBackdrop.night(),
        brightness: Brightness.dark,
      );
      final day = await _show(
        tester,
        backdrop: const FrostedBackdrop.night(),
        brightness: Brightness.light,
      );
      for (final word in pageWords) {
        // The sky's ink, as the night draws it over the same sky...
        expect(day[word]!.ink, night[word]!.ink, reason: word);
        // ...and readable against the sky behind the word.
        expect(day[word]!.contrast, greaterThan(3), reason: word);
      }
    },
  );

  testWidgets(
    "over a light picture by night, the page's words take the day's ink",
    (tester) async {
      // The picture leaves the cache with the test.
      addTearDown(() {
        imageCache
          ..clear()
          ..clearLiveImages();
      });
      final picture = await _lightPicture(tester);
      final words = await _show(
        tester,
        backdrop: FrostedBackdrop.image(picture),
        brightness: Brightness.dark,
        picture: picture,
      );
      for (final word in pageWords) {
        expect(words[word]!.contrast, greaterThan(4.5), reason: word);
        expect(
          words[word]!.ink.computeLuminance(),
          lessThan(.2),
          reason: '$word stands in a dark ink',
        );
      }
    },
  );

  testWidgets("words on glass keep the glass's ink over the night sky by day", (
    tester,
  ) async {
    final dawn = await _show(
      tester,
      backdrop: const FrostedBackdrop.dawn(),
      brightness: Brightness.light,
    );
    final night = await _show(
      tester,
      backdrop: const FrostedBackdrop.night(),
      brightness: Brightness.light,
    );
    // The chosen tab's word on its plate, the field's hint in its well and
    // the top bar's title on its glass.
    for (final word in const ['Past', 'A city or a place', 'Trips']) {
      expect(night[word]!.ink, dawn[word]!.ink, reason: word);
      expect(night[word]!.contrast, greaterThan(4.5), reason: word);
    }
  });
}
