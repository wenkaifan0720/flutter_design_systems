// Long words and large text in the parts: the numbers of a ruler, the label
// of a gauge or a dial, tags, links and their like keep their size, stay apart
// and stay inside the part, on a phone and on a desk, at 100% and 200% text
// and in both reading directions.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// A reader: the direction they read in and an app's words for them.
enum _Reader {
  german(
    TextDirection.ltr,
    'Arbeitszeit in dieser Woche gesamt',
    'Vierteljährliche Feldaufnahmen und Gemeinschaftsworkshops',
  ),
  arabic(
    TextDirection.rtl,
    'إجمالي ساعات الأسبوع حتى الآن',
    'برنامج ربع سنوي للتسجيل الميداني وورش العمل المجتمعية',
  );

  const _Reader(this.direction, this.title, this.long);

  final TextDirection direction;
  final String title;
  final String long;

  /// A count of hours as this reader's app writes it.
  String hours(double value) {
    final n = '${value.round()}';
    if (this == german) return '$n Std.';
    final digits = [
      for (final c in n.codeUnits) String.fromCharCode(0x660 + c - 0x30),
    ];
    return '${digits.join()} س';
  }
}

final _rulers = <String, Widget Function(_Reader)>{
  'a number every five': (r) => PixelRulerPicker(
    value: 35,
    min: 5,
    max: 60,
    majorEvery: 5,
    format: (v, _) => r.hours(v),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'a number every ten': (r) => PixelRulerPicker(
    value: 42,
    format: (v, _) => r.hours(v),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'wide numbers': (r) => PixelRulerPicker(
    value: 12500,
    min: 10000,
    max: 20000,
    step: 100,
    majorEvery: 5,
    format: (v, _) => '${v.round()} kcal',
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
};

final _fits = <String, Widget Function(_Reader)>{
  'tag': (r) => PixelBadge(label: r.long),
  'chip': (r) =>
      PixelChip(label: Text(r.long), selected: true, onSelected: (_) {}),
  'link': (r) => PixelLink(Text(r.long), onPressed: () {}),
  'disclosure': (r) =>
      PixelDisclosure(title: Text(r.long), child: Text(r.long)),
  'disclosureSub': (r) => PixelDisclosure(
    title: Text(r.long),
    trailing: PixelText(r.title),
    child: Text(r.long),
  ),
};

const _part = ValueKey('part');

/// [part] at the start of a page [width] wide.
Future<void> _show(
  WidgetTester tester,
  Widget part, {
  _Reader reader = _Reader.german,
  TextDirection? direction,
  double scale = 1,
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 1600);
  await tester.pumpWidget(
    PixelApp(
      key: UniqueKey(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: direction ?? reader.direction,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: KeyedSubtree(key: _part, child: part),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Runs [check] for both readers, at 100% and 200% text, on each width.
Future<void> _everywhere(
  WidgetTester tester,
  Widget Function(_Reader) part,
  Future<void> Function(_Reader reader, double scale, String at) check,
) async {
  await tester.runAsync(pixelLoadFonts);
  for (final width in const [390.0, 820.0, 1440.0]) {
    for (final scale in const [1.0, 2.0]) {
      for (final reader in _Reader.values) {
        await _show(
          tester,
          part(reader),
          reader: reader,
          scale: scale,
          width: width,
        );
        await check(reader, scale, '${reader.name} ${scale}x at $width');
      }
    }
  }
}

/// A painted line of words: its ink and the clip it is painted through.
typedef _Line = ({Rect ink, Rect? clip});

/// Keeps where each line of words is painted.
class _WordCanvas extends TestRecordingCanvas {
  final lines = <_Line>[];
  final _saved = <(Matrix4, Rect?)>[];
  var _place = Matrix4.identity();
  Rect? _clip;

  void _push() => _saved.add((_place.clone(), _clip));

  void _narrow(Rect rect) {
    final to = MatrixUtils.transformRect(_place, rect);
    _clip = _clip?.intersect(to) ?? to;
  }

  @override
  void save() {
    _push();
    super.save();
  }

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    _push();
    super.saveLayer(bounds, paint);
  }

  @override
  void restore() {
    final (place, clip) = _saved.removeLast();
    _place = place;
    _clip = clip;
    super.restore();
  }

  @override
  void clipRect(
    Rect rect, {
    ui.ClipOp clipOp = ui.ClipOp.intersect,
    bool doAntiAlias = true,
  }) => _narrow(rect);

  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) =>
      _narrow(rrect.outerRect);

  @override
  void clipPath(Path path, {bool doAntiAlias = true}) =>
      _narrow(path.getBounds());

  @override
  void translate(double dx, double dy) =>
      _place = _place.multiplied(Matrix4.translationValues(dx, dy, 0));

  @override
  void rotate(double radians) =>
      _place = _place.multiplied(Matrix4.rotationZ(radians));

  @override
  void scale(double sx, [double? sy]) =>
      _place = _place.multiplied(Matrix4.diagonal3Values(sx, sy ?? sx, 1));

  @override
  void transform(Float64List matrix4) =>
      _place = _place.multiplied(Matrix4.fromFloat64List(matrix4));

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    for (final line in paragraph.computeLineMetrics()) {
      if (line.width < 1) continue;
      // The letters' own height, inside the line's.
      final ink = Rect.fromLTRB(
        offset.dx + line.left,
        offset.dy + line.baseline - line.ascent * .7,
        offset.dx + line.left + line.width,
        offset.dy + line.baseline + line.descent * .3,
      );
      lines.add((ink: MatrixUtils.transformRect(_place, ink), clip: _clip));
    }
  }
}

/// Paints every layer on the one canvas.
class _WordContext extends TestRecordingPaintingContext {
  _WordContext(super.canvas);

  @override
  void pushLayer(
    Layer childLayer,
    PaintingContextCallback painter,
    Offset offset, {
    Rect? childPaintBounds,
  }) => painter(this, offset);

  // The base class leaves the offset out of the transform.
  @override
  TransformLayer? pushTransform(
    bool needsCompositing,
    Offset offset,
    Matrix4 transform,
    PaintingContextCallback painter, {
    TransformLayer? oldLayer,
  }) {
    final place = Matrix4.translationValues(offset.dx, offset.dy, 0)
      ..multiply(transform)
      ..multiply(Matrix4.translationValues(-offset.dx, -offset.dy, 0));
    canvas
      ..save()
      ..transform(place.storage);
    painter(this, offset);
    canvas.restore();
    return null;
  }
}

/// Every line of words the part paints, in its own frame.
List<_Line> _linesOf(WidgetTester tester) {
  final canvas = _WordCanvas();
  _box(tester).paint(_WordContext(canvas), Offset.zero);
  return canvas.lines;
}

RenderBox _box(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byKey(_part));

/// The tour's first step on a page of [size].
Future<void> _tour(
  WidgetTester tester,
  _Reader r, {
  required double scale,
  required Size size,
}) async {
  tester.view.physicalSize = size;
  final target = GlobalKey();
  final child = Align(
    alignment: const Alignment(0, -.6),
    child: SizedBox(key: target, width: 120, height: 40),
  );
  await tester.pumpWidget(
    PixelApp(
      key: UniqueKey(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: r.direction,
            child: PixelTour(
              steps: [
                PixelTourStep(
                  target: target,
                  title: Text(r.title),
                  body: Text(r.long),
                ),
                PixelTourStep(
                  target: target,
                  title: Text(r.title),
                  body: Text(r.long),
                ),
              ],
              step: 0,
              onStepChanged: (_) {},
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
    view.first.devicePixelRatio = 1;
  });
  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
    view.first.reset();
  });

  for (final MapEntry(key: name, value: part) in _rulers.entries) {
    testWidgets('ruler, $name: numbers apart and whole', (tester) async {
      await _everywhere(tester, part, (reader, scale, at) async {
        expect(tester.takeException(), isNull, reason: at);
        // The numbers are the lowest line of words; the scale's ends clip them.
        final lines = _linesOf(tester);
        final foot = lines.map((line) => line.ink.center.dy).reduce(math.max);
        final numbers = [
          for (final line in lines)
            if (line.clip case final clip?
                when clip.overlaps(line.ink) &&
                    (line.ink.center.dy - foot).abs() < 2)
              line,
        ]..sort((a, b) => a.ink.left.compareTo(b.ink.left));
        expect(numbers, isNotEmpty, reason: at);
        for (final (i, one) in numbers.indexed) {
          if (i > 0) {
            expect(
              one.ink.left,
              greaterThan(numbers[i - 1].ink.right),
              reason: '$at: two numbers meet',
            );
          }
          expect(one.ink.left, greaterThan(one.clip!.left - 1), reason: at);
          expect(one.ink.right, lessThan(one.clip!.right + 1), reason: at);
        }
      });
    });
  }

  for (final MapEntry(key: name, value: part) in _fits.entries) {
    testWidgets('$name: long words stay inside it', (tester) async {
      await _everywhere(tester, part, (reader, scale, at) async {
        expect(tester.takeException(), isNull, reason: at);
        final page = tester.view.physicalSize.width;
        final box = tester.getRect(find.byKey(_part));
        expect(box.left, greaterThan(31), reason: at);
        expect(box.right, lessThan(page - 31), reason: at);
      });
    });
  }

  testWidgets("the tour card's buttons stay on the screen", (tester) async {
    await tester.runAsync(pixelLoadFonts);
    for (final size in const [
      Size(390, 844),
      Size(820, 1180),
      Size(1440, 900),
    ]) {
      for (final scale in const [1.0, 2.0]) {
        for (final reader in _Reader.values) {
          final at = '${reader.name} ${scale}x at ${size.width}';
          await _tour(tester, reader, scale: scale, size: size);
          expect(tester.takeException(), isNull, reason: at);
          final screen = Offset.zero & size;
          expect(
            screen.expandToInclude(
              tester.getRect(find.byType(PixelButton).last),
            ),
            screen,
            reason: at,
          );
        }
      }
    }
  });

  testWidgets('a fold stays round its line as the line grows', (tester) async {
    await tester.runAsync(pixelLoadFonts);
    final title = GlobalKey<_GrowsState>();
    final end = GlobalKey<_GrowsState>();
    for (final reader in _Reader.values) {
      await _show(
        tester,
        PixelDisclosure(
          title: _Grows(const Size(80, 16), key: title),
          trailing: _Grows(const Size(40, 16), key: end),
          child: const SizedBox(height: 40),
        ),
        reader: reader,
      );
      final part = find.byKey(_part);
      final first = tester.getSize(part);
      void holds(String reason) {
        expect(tester.takeException(), isNull, reason: reason);
        final all = tester.getRect(part);
        final words = tester.getRect(find.byKey(title));
        final note = tester.getRect(find.byKey(end));
        for (final one in [words, note]) {
          expect(all.expandToInclude(one), all, reason: reason);
        }
        expect(
          reader.direction == TextDirection.ltr
              ? note.left - words.right
              : words.left - note.right,
          greaterThan(0),
          reason: reason,
        );
      }

      holds('at first');
      for (final (key, name) in [(title, 'title'), (end, 'end')]) {
        final from = key.currentState!._size;
        await _grow(tester, key, const Size(60, 90));
        holds('a taller $name');
        expect(tester.getSize(find.byKey(key)).height, 90);
        expect(tester.getSize(part).height, greaterThanOrEqualTo(90));
        await _grow(tester, key, from);
        holds('$name as it was');
        expect(tester.getSize(part), first);
      }
      await _grow(tester, end, const Size(220, 16));
      holds('a wider end');
      expect(tester.getSize(find.byKey(end)).width, greaterThan(100));
    }
  });

  testWidgets("a tour's card grows with its words", (tester) async {
    await tester.runAsync(pixelLoadFonts);
    final body = GlobalKey<_GrowsState>();
    await _show(
      tester,
      SizedBox(
        height: 600,
        child: PixelTour(
          step: 0,
          onStepChanged: (_) {},
          steps: [
            PixelTourStep(
              title: const Text('One'),
              body: _Grows(const Size(40, 20), key: body),
            ),
          ],
          child: const SizedBox.expand(),
        ),
      ),
    );
    final first = tester.getRect(find.text('Done')).top;
    await _grow(tester, body, const Size(40, 200));
    expect(tester.takeException(), isNull);
    final content = tester.getRect(find.byKey(body));
    final key = tester.getRect(find.text('Done'));
    expect(content.height, 200);
    expect(key.top, greaterThanOrEqualTo(content.bottom));
    await _grow(tester, body, const Size(40, 20));
    expect(tester.getRect(find.text('Done')).top, closeTo(first, .1));
  });
}

/// Contents that change their own size, as a fold or a growing field does:
/// nothing round them is built again.
class _Grows extends StatefulWidget {
  const _Grows(this.from, {super.key});

  final Size from;

  @override
  State<_Grows> createState() => _GrowsState();
}

class _GrowsState extends State<_Grows> {
  late Size _size = widget.from;

  void to(Size size) => setState(() => _size = size);

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(size: _size);
}

/// Has the contents under [key] take [size] by their own state.
Future<void> _grow(
  WidgetTester tester,
  GlobalKey<_GrowsState> key,
  Size size,
) async {
  key.currentState!.to(size);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}
