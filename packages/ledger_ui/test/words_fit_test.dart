// Long words and large text in the parts: the numbers of a ruler, the label
// of a gauge or a dial, tags, links and their like keep their size, stay apart
// and stay inside the part, on a phone and on a desk, at 100% and 200% text
// and in both reading directions.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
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
  'a number every five': (r) => LedgerRulerPicker(
    value: 35,
    min: 5,
    max: 60,
    majorEvery: 5,
    valueFormat: _Hours(r),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'a number every ten': (r) => LedgerRulerPicker(
    value: 42,
    label: r.title,
    valueFormat: _Hours(r),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'wide numbers': (r) => LedgerRulerPicker(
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
  'dial': (r) => LedgerDialPicker(
    value: 21,
    min: 10,
    max: 30,
    label: r.title,
    valueFormat: _Hours(r),
    onChanged: (_) {},
  ),
};

final _fits = <String, Widget Function(_Reader)>{
  'tag': (r) => LedgerTag(Text(r.long)),
  'chip': (r) => LedgerChip(Text(r.long), selected: true, onTap: () {}),
  'link': (r) => LedgerMoreLink(Text(r.long), onTap: () {}),
  'disclosure': (r) =>
      LedgerDisclosure(title: Text(r.long), child: Text(r.long)),
  'disclosureSub': (r) => LedgerDisclosure(
    title: Text(r.long),
    note: Text(r.title),
    child: Text(r.long),
  ),
  'pill': (r) => LedgerPill(Text(r.long)),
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
    LedgerApp(
      key: UniqueKey(),
      currency: 'EUR',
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
  await tester.runAsync(ledgerLoadFonts);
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

/// Parts whose room at the start is not their room at the end.
final _mirrored = <String, Widget Function()>{
  "a message composer": () =>
      LedgerComposer(hintText: 'Message', onSubmitted: () {}),
  "a message composer that attaches": () => LedgerComposer(
    hintText: 'Message',
    onSubmitted: () {},
    onAttachPressed: () {},
  ),
  "an assistant's composer": () => LedgerComposer(
    hintText: 'Message',
    kind: LedgerComposerKind.assistant,
    onSubmitted: () {},
  ),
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

  for (final MapEntry(key: name, value: part) in _mirrored.entries) {
    testWidgets('$name: right to left mirrors left to right', (tester) async {
      await tester.runAsync(ledgerLoadFonts);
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

  testWidgets("a gauge's row: long labels stay on it and apart", (
    tester,
  ) async {
    await _everywhere(
      tester,
      (r) => LedgerGauge(
        ratio: .6,
        pace: .5,
        startLabel: Text(r.hours(0)),
        endLabel: Text(r.hours(40)),
        paceLabel: Text(r.title),
        budgetLabel: Text(r.title),
      ),
      (reader, scale, at) async {
        expect(tester.takeException(), isNull, reason: at);
        final row = (Offset.zero & _box(tester).size).inflate(1);
        final lines = _linesOf(tester);
        expect(lines, hasLength(4), reason: at);
        for (final (i, one) in lines.indexed) {
          expect(row.expandToInclude(one.ink), row, reason: at);
          for (final other in lines.skip(i + 1)) {
            expect(one.ink.overlaps(other.ink), isFalse, reason: at);
          }
        }
      },
    );
  });

  testWidgets('the watermark: right to left mirrors left to right', (
    tester,
  ) async {
    await tester.runAsync(ledgerLoadFonts);
    for (final width in const [390.0, 1440.0]) {
      Future<(Rect part, Rect art)> places(TextDirection direction) async {
        await _show(
          tester,
          const SizedBox(width: 560, height: 600, child: LedgerWatermark()),
          direction: direction,
          width: width,
        );
        return (
          tester.getRect(find.byKey(_part)),
          tester.getRect(find.byType(LedgerGuilloche)),
        );
      }

      final (part, art) = await places(TextDirection.ltr);
      final (other, mirrored) = await places(TextDirection.rtl);
      expect(
        other.right - mirrored.right,
        moreOrLessEquals(art.left - part.left, epsilon: .1),
        reason: 'at $width',
      );
    }
  });

  testWidgets('a fold stays round its line as the line grows', (tester) async {
    await tester.runAsync(ledgerLoadFonts);
    final title = GlobalKey<_GrowsState>();
    final end = GlobalKey<_GrowsState>();
    for (final reader in _Reader.values) {
      await _show(
        tester,
        LedgerDisclosure(
          title: _Grows(const Size(80, 16), key: title),
          note: _Grows(const Size(40, 16), key: end),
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

  testWidgets("a gauge's labels stay apart as one grows", (tester) async {
    await tester.runAsync(ledgerLoadFonts);
    final start = GlobalKey<_GrowsState>();
    final middle = GlobalKey<_GrowsState>();
    for (final reader in _Reader.values) {
      await _show(
        tester,
        LedgerGauge(
          ratio: .4,
          budgetAt: .5,
          startLabel: _Grows(const Size(40, 12), key: start),
          budgetLabel: _Grows(const Size(40, 12), key: middle),
        ),
        reader: reader,
      );
      double apart() {
        final from = tester.getRect(find.byKey(start));
        final budget = tester.getRect(find.byKey(middle));
        return reader.direction == TextDirection.ltr
            ? budget.left - from.right
            : from.left - budget.right;
      }

      expect(apart(), greaterThan(0));
      await _grow(tester, start, const Size(200, 12));
      expect(tester.getSize(find.byKey(start)).width, 200);
      expect(apart(), greaterThan(0));
    }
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
