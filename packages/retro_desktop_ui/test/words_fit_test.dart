// Long words and large text in the parts: the numbers of a ruler, the label
// of a gauge or a dial, tags, links and their like keep their size, stay apart
// and stay inside the part, on a phone and on a desk, at 100% and 200% text
// and in both reading directions.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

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

class _Hours extends RawChartValueFormat {
  const _Hours(this.reader);

  final _Reader reader;

  @override
  String format(
    double value,
    RawWidgetsLocalizations l, {
    int? fractionDigits,
  }) => reader.hours(value);
}

final _rulers = <String, Widget Function(_Reader)>{
  'a number every five': (r) => RetroDesktopRulerPicker(
    value: 35,
    min: 5,
    max: 60,
    majorEvery: 5,
    valueFormat: _Hours(r),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'a number every ten': (r) => RetroDesktopRulerPicker(
    value: 42,
    label: r.title,
    valueFormat: _Hours(r),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'wide numbers': (r) => RetroDesktopRulerPicker(
    value: 12500,
    min: 10000,
    max: 20000,
    step: 100,
    majorEvery: 5,
    valueFormat: const RawChartValueFormat(suffix: ' kcal'),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
};

final _dials = <String, Widget Function(_Reader)>{
  'gauge': (r) => RetroDesktopGauge(
    value: 27,
    max: 40,
    label: r.title,
    valueFormat: _Hours(r),
  ),
  'dial': (r) => RetroDesktopDialPicker(
    value: 21,
    min: 10,
    max: 30,
    label: r.title,
    valueFormat: _Hours(r),
    onChanged: (_) {},
  ),
};

final _fits = <String, Widget Function(_Reader)>{
  'tag': (r) => RetroDesktopTag(Text(r.long)),
  'chip': (r) =>
      RetroDesktopChip(Text(r.long), selected: true, onPressed: () {}),
  'link': (r) => RetroDesktopLink(Text(r.long), onPressed: () {}),
  'disclosure': (r) =>
      RetroDesktopDisclosure(title: Text(r.long), child: Text(r.long)),
  'disclosureSub': (r) => RetroDesktopDisclosure(
    title: Text(r.long),
    subtitle: Text(r.long),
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
    RetroDesktopApp(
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
  await tester.runAsync(retroDesktopLoadFonts);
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

/// The page as pixels, four bytes each.
Future<Uint8List> _pixels(WidgetTester tester) async {
  // ignore: invalid_use_of_protected_member
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  late ByteData bytes;
  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    bytes = (await image.toByteData())!;
  });
  return bytes.buffer.asUint8List();
}

/// Parts whose room at the start is not their room at the end.
final _mirrored = <String, Widget Function()>{
  // One nobody can tick: no reach for a finger stands at its start.
  "a task row": () => const RetroDesktopTaskRow(title: Text('Field notes')),
};

/// How far the part's words stand from its start and from its end.
({double start, double end}) _insets(
  WidgetTester tester,
  TextDirection direction,
) {
  final part = tester.getRect(find.byKey(_part));
  final words = [
    for (final paragraph in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: find.byKey(_part), matching: find.byType(RichText)),
    ))
      MatrixUtils.transformRect(
        paragraph.getTransformTo(null),
        Offset.zero & paragraph.size,
      ),
  ];
  final left = words.map((r) => r.left).reduce(math.min) - part.left;
  final right = part.right - words.map((r) => r.right).reduce(math.max);
  return direction == TextDirection.ltr
      ? (start: left, end: right)
      : (start: right, end: left);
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

  for (final MapEntry(key: name, value: part) in _dials.entries) {
    testWidgets('$name: its label at its own size, its words apart', (
      tester,
    ) async {
      await _everywhere(tester, part, (reader, scale, at) async {
        expect(tester.takeException(), isNull, reason: at);
        final label = tester.renderObject<RenderParagraph>(
          find.byWidgetPredicate(
            (w) =>
                w is RichText &&
                w.text.toPlainText().toLowerCase() ==
                    reader.title.toLowerCase(),
          ),
        );
        expect(
          label.getTransformTo(_box(tester)).entry(0, 0),
          greaterThan(.99),
          reason: '$at: the label is drawn smaller',
        );
        final frame = (Offset.zero & _box(tester).size).inflate(1);
        final lines = _linesOf(tester);
        for (final (i, one) in lines.indexed) {
          expect(
            frame.expandToInclude(one.ink),
            frame,
            reason: '$at: words outside the part',
          );
          for (final other in lines.skip(i + 1)) {
            expect(
              one.ink.deflate(.5).overlaps(other.ink),
              isFalse,
              reason: '$at: ${one.ink} and ${other.ink} meet',
            );
          }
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

  for (final name in const ['a number every five', 'dial']) {
    testWidgets('$name: paints nothing outside its own box', (tester) async {
      await tester.runAsync(retroDesktopLoadFonts);
      for (final width in const [390.0, 1440.0]) {
        for (final scale in const [1.0, 2.0]) {
          for (final reader in _Reader.values) {
            final at = '${reader.name} ${scale}x at $width';
            final part = (_rulers[name] ?? _dials[name])!;
            await _show(
              tester,
              part(reader),
              reader: reader,
              scale: scale,
              width: width,
            );
            final box = tester.getRect(find.byKey(_part));
            final drawn = await _pixels(tester);
            await _show(
              tester,
              SizedBox.fromSize(size: box.size),
              reader: reader,
              scale: scale,
              width: width,
            );
            final empty = await _pixels(tester);
            final row = width.round();
            var outside = 0;
            for (var y = 0; y < 1600; y++) {
              for (var x = 0; x < row; x++) {
                if (box.inflate(1).contains(Offset(x + .5, y + .5))) continue;
                final i = (y * row + x) * 4;
                if ((drawn[i] - empty[i]).abs() > 24) outside++;
              }
            }
            expect(outside, 0, reason: at);
          }
        }
      }
    });
  }

  for (final MapEntry(key: name, value: part) in _mirrored.entries) {
    testWidgets('$name: right to left mirrors left to right', (tester) async {
      await tester.runAsync(retroDesktopLoadFonts);
      for (final width in const [390.0, 1440.0]) {
        for (final scale in const [1.0, 2.0]) {
          final at = '${scale}x at $width';
          await _show(tester, part(), scale: scale, width: width);
          final ltr = _insets(tester, TextDirection.ltr);
          await _show(
            tester,
            part(),
            direction: TextDirection.rtl,
            scale: scale,
            width: width,
          );
          final rtl = _insets(tester, TextDirection.rtl);
          expect(
            rtl.start,
            moreOrLessEquals(ltr.start, epsilon: .6),
            reason: at,
          );
          expect(rtl.end, moreOrLessEquals(ltr.end, epsilon: .6), reason: at);
        }
      }
    });
  }
}
