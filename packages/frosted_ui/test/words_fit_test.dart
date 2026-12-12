// Long words and large text in the parts: the numbers of a ruler, the label
// of a gauge or a dial, tags, links and their like keep their size, stay apart
// and stay inside the part, on a phone and on a desk, at 100% and 200% text
// and in both reading directions.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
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
  'a number every five': (r) => FrostedRulerPicker(
    value: 35,
    min: 5,
    max: 60,
    majorEvery: 5,
    format: (v, _) => r.hours(v),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'a number every ten': (r) => FrostedRulerPicker(
    value: 42,
    format: (v, _) => r.hours(v),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'wide numbers': (r) => FrostedRulerPicker(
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

final _dials = <String, Widget Function(_Reader)>{
  'gauge': (r) =>
      FrostedGauge(value: 27, max: 40, label: r.title, valueFormat: _Hours(r)),
  'dial': (r) => FrostedDialPicker(
    value: 21,
    min: 10,
    max: 30,
    label: r.title,
    format: (v, _) => r.hours(v),
    onChanged: (_) {},
  ),
};

final _fits = <String, Widget Function(_Reader)>{
  'tag': (r) => FrostedTag(Text(r.long)),
  'chip': (r) => FrostedChip(Text(r.long), selected: true, onPressed: () {}),
  'link': (r) => FrostedButton(onPressed: () {}, child: Text(r.long)),
  'disclosure': (r) =>
      FrostedDisclosure(title: Text(r.long), child: Text(r.long)),
  'disclosureSub': (r) => FrostedDisclosure(
    title: Text(r.long),
    meta: Text(r.title),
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
    FrostedApp(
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
  await tester.runAsync(frostedLoadFonts);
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
  "a picker row": () => FrostedPickerRow(
    label: const SizedBox(),
    title: const Text('Everyday'),
    onPressed: () {},
  ),
  "a navigation drawer": () => const SizedBox(
    width: 260,
    height: 400,
    child: FrostedNavigationDrawer(
      header: Text('Field notes'),
      footer: Text('Account'),
      items: [
        FrostedNavItem(SizedBox(), Text('Home')),
        FrostedNavItem(SizedBox(), Text('Records')),
      ],
    ),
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
      await tester.runAsync(frostedLoadFonts);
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

  testWidgets(
    "a select's field grows with its words, the words in its middle",
    (tester) async {
      await _everywhere(
        tester,
        (r) => FrostedSelect<int>(
          options: [FrostedSelectOption(1, Text(r.title))],
          value: 1,
          onChanged: (_) {},
        ),
        (reader, scale, at) async {
          final words = tester.getRect(find.text(reader.title));
          final field = tester.getRect(
            find.ancestor(
              of: find.text(reader.title),
              matching: find.byWidgetPredicate(
                (w) => '${w.runtimeType}' == 'FrostedWell',
              ),
            ),
          );
          expect(field.height - words.height, greaterThan(16), reason: at);
          expect(
            words.center.dy,
            moreOrLessEquals(field.center.dy, epsilon: 1),
            reason: at,
          );
        },
      );
    },
  );

  testWidgets('a settings group of one row and no title has it in the middle', (
    tester,
  ) async {
    await _everywhere(
      tester,
      (r) => FrostedSettingsGroup(
        children: [
          FrostedSwitchRow(
            label: Text(r.title),
            value: true,
            onChanged: (_) {},
          ),
        ],
      ),
      (reader, scale, at) async {
        expect(
          tester.getCenter(find.byType(FrostedSwitchRow)).dy,
          moreOrLessEquals(tester.getCenter(find.byKey(_part)).dy, epsilon: 1),
          reason: at,
        );
      },
    );
  });

  testWidgets('a field and a group grow with what they hold', (tester) async {
    await tester.runAsync(frostedLoadFonts);
    final row = GlobalKey<_GrowsState>();
    final words = TextEditingController();
    addTearDown(words.dispose);
    for (final reader in _Reader.values) {
      words.clear();
      await _show(
        tester,
        FrostedSettingsGroup(
          children: [
            FrostedTextField(
              labelText: reader.title,
              controller: words,
              maxLines: null,
            ),
            _Grows(const Size(40, 20), key: row),
          ],
        ),
        reader: reader,
      );
      final field = find.byType(FrostedTextField);
      final group = find.byType(FrostedSettingsGroup);
      final fieldFirst = tester.getSize(field).height;
      final first = tester.getSize(group).height;

      words.text = 'a\nb\nc\nd';
      await _grow(tester, row, const Size(40, 90));
      expect(tester.takeException(), isNull);
      final more = tester.getSize(field).height - fieldFirst;
      expect(more, greaterThan(30));
      expect(tester.getSize(group).height, closeTo(first + more + 70, .1));

      words.clear();
      await _grow(tester, row, const Size(40, 20));
      expect(tester.getSize(group).height, closeTo(first, .1));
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
