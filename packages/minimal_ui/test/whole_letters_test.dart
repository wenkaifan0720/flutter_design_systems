// Large text in the parts: on a phone, a tablet and a desk, at 100% and 200%
// text and in both reading directions, a control grows with its words and cuts
// none of their letters (in Arabic a dot or a tail is part of the word); a
// ruler's needle stands clear of the number it picks; and the labels along a
// scatter chart's foot keep one step.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

/// An Arabic typeface the repository keeps, under a name of the test's own.
const _arabicFont = 'TestArabic';

/// A reader: the direction they read in and the words their app shows.
enum _Reader {
  german(
    TextDirection.ltr,
    title: 'Eintrag jgpq',
    label: 'Sprache',
    value: 'Größe jgpq',
    other: 'Englisch',
    action: 'Einfügen jg',
    hint: 'Aufgaben jgpq',
    pair: ['Einzelheiten', 'Einzelgespräche'],
    trio: ['System', 'Hell', 'Dunkel gjpq'],
  ),
  arabic(
    TextDirection.rtl,
    title: 'إضافة تسجيل',
    label: 'اللغة',
    value: 'العربية',
    other: 'الإنجليزية',
    action: 'إرسال رد يومي',
    hint: 'البحث في المهام',
    pair: ['التفاصيل', 'التعليقات'],
    trio: ['النظام', 'فاتح', 'داكن'],
  );

  const _Reader(
    this.direction, {
    required this.title,
    required this.label,
    required this.value,
    required this.other,
    required this.action,
    required this.hint,
    required this.pair,
    required this.trio,
  });

  final TextDirection direction;
  final String title;
  final String label;
  final String value;
  final String other;
  final String action;
  final String hint;
  final List<String> pair;
  final List<String> trio;

  String _digits(int n) => this == german
      ? '$n'
      : String.fromCharCodes([
          for (final c in '$n'.codeUnits) 0x660 + c - 0x30,
        ]);

  /// A count of hours as this reader's app writes it.
  String hours(double value) =>
      '${_digits(value.round())} ${this == german ? 'Std.' : 'س'}';

  /// A length of time as this reader's app writes it.
  String minutes(double value) {
    final (h, m) = (value.round() ~/ 60, value.round() % 60);
    final (hour, minute) = this == german ? ('h', 'm') : (' س', ' د');
    return [
      if (h > 0 || m == 0) '${_digits(h)}$hour',
      if (m > 0) '${_digits(m)}$minute',
    ].join(' ');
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

class _Minutes extends RawChartValueFormat {
  const _Minutes(this.reader);

  final _Reader reader;

  @override
  String format(
    double value,
    RawWidgetsLocalizations l, {
    int? fractionDigits,
  }) => reader.minutes(value);
}

const _tasks = [
  RawChartSeries(
    label: 'Studio',
    points: [
      RawChartPoint(45, 40),
      RawChartPoint(60, 50),
      RawChartPoint(90, 75),
      RawChartPoint(120, 110),
    ],
  ),
  RawChartSeries(
    label: 'Feld',
    points: [
      RawChartPoint(30, 30),
      RawChartPoint(90, 105),
      RawChartPoint(120, 150),
    ],
  ),
];

TextEditingController _typed(String text) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

final _controls = <String, Widget Function(_Reader)>{
  'dialog': (r) => MinimalDialog(title: Text(r.title), message: Text(r.value)),
  'sheet': (r) => MinimalBottomSheet(
    title: Text(r.title),
    child: const SizedBox(height: 40),
  ),
  'side sheet': (r) => SizedBox(
    height: 320,
    child: MinimalSheet(
      title: Text(r.title),
      onClose: () {},
      child: const SizedBox(height: 40),
    ),
  ),
  'select': (r) => MinimalSelect<int>(
    labelText: r.label,
    value: 1,
    options: [MinimalSelectOption(1, r.value), MinimalSelectOption(2, r.other)],
    onChanged: (_) {},
  ),
  'segmented control': (r) => MinimalSegmentedButton<int>(
    segments: [
      for (final (i, word) in r.trio.indexed)
        MinimalButtonSegment(i, Text(word)),
    ],
    value: 0,
    onChanged: (_) {},
    expand: true,
  ),
  'segmented pair': (r) => MinimalSegmentedButton<int>(
    segments: [
      for (final (i, word) in r.pair.indexed)
        MinimalButtonSegment(i, Text(word)),
    ],
    value: 0,
    onChanged: (_) {},
    expand: true,
  ),
  'text field': (r) =>
      MinimalTextField(labelText: r.label, controller: _typed(r.value)),
  'empty text field': (r) =>
      MinimalTextField(labelText: r.label, hintText: r.value),
  'search field': (r) => MinimalSearchField(controller: _typed(r.value)),
  'empty search field': (r) => MinimalSearchField(hintText: r.hint),
  'combobox': (r) => MinimalCombobox<String>(
    labelText: r.label,
    options: [r.value, r.other],
    value: r.value,
    onSelected: (_) {},
  ),
  'tag input': (r) => MinimalMultiSelect<String>(
    labelText: r.label,
    values: [r.value, r.other],
    onChanged: (_) {},
  ),
  'date and time picker': (r) => MinimalDateTimePicker(
    labelText: r.label,
    value: DateTime(2026, 11, 20, 14, 30),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: (_) {},
  ),
  'number field': (r) => MinimalNumberField(
    labelText: r.label,
    value: 20,
    onChanged: (_) {},
    min: 0,
    max: 100,
  ),
  'chosen chip': (r) =>
      MinimalChip(Text(r.value), selected: true, onPressed: () {}),
  'chip': (r) => MinimalChip(Text(r.value), selected: false, onPressed: () {}),
  'button': (r) => MinimalButton(onPressed: () {}, child: Text(r.action)),
  'button group': (r) => MinimalButtonGroup(
    items: [
      for (final word in r.pair)
        MinimalButtonGroupItem(label: Text(word), onPressed: () {}),
    ],
  ),
  'toggle group': (r) => MinimalToggleGroup<int>(
    items: [
      for (final (i, word) in r.pair.indexed)
        MinimalToggleItem(i, label: Text(word)),
    ],
    selected: const {0},
    onSelectionChanged: (_) {},
  ),
  'split button': (r) =>
      MinimalSplitButton(r.action, onPressed: () {}, actions: const []),
};

final _rulers = <String, Widget Function(_Reader)>{
  'a number every five': (r) => MinimalRulerPicker(
    value: 20,
    min: 5,
    max: 60,
    majorEvery: 5,
    valueFormat: _Hours(r),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
  'a number every ten': (r) => MinimalRulerPicker(
    value: 20,
    min: 0,
    max: 100,
    valueFormat: _Hours(r),
    semanticLabel: r.title,
    onChanged: (_) {},
  ),
};

Widget _scatter(_Reader r) => MinimalScatterChart(
  series: _tasks,
  semanticLabel: r.title,
  formatX: r.minutes,
  valueFormat: _Minutes(r),
);

/// [face] with the Arabic typeface behind it.
RawTypeface _withArabic(RawTypeface face) => RawTypeface(
  family: face.family,
  package: face.package,
  capHeight: face.capHeight,
  fallback: const [_arabicFont],
);

Future<void> _loadFonts() async {
  await minimalLoadFonts();
  final file = File('../civic_ui/assets/fonts/NotoSansArabic-400.ttf');
  final bytes = file.readAsBytesSync().buffer.asByteData();
  for (final family in const [
    _arabicFont,
    'packages/minimal_ui/$_arabicFont',
  ]) {
    await (FontLoader(family)..addFont(Future.value(bytes))).load();
  }
}

/// The app round [home], for a [reader].
Widget _app(_Reader reader, Widget home) {
  return MinimalApp(
    debugShowCheckedModeBanner: false,
    supportedLocales: RawWidgetsLocalizations.supportedLocales,
    builder: (context, page) =>
        Directionality(textDirection: reader.direction, child: page!),
    light: MinimalThemeData.standard().copyWith(
      typeface: MinimalTypeface(
        sans: _withArabic(MinimalTypeface.geist),
        mono: _withArabic(MinimalTypeface.geistMono),
      ),
    ),
    home: home,
  );
}

/// [parts] down a page [width] wide, each under its own name as a key.
Future<void> _show(
  WidgetTester tester,
  Map<String, Widget> parts, {
  required _Reader reader,
  double scale = 1,
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 12000);
  final locale = Locale(reader == _Reader.german ? 'de' : 'ar');
  tester.platformDispatcher
    ..textScaleFactorTestValue = scale
    ..localeTestValue = locale
    ..localesTestValue = [locale];
  await tester.pumpWidget(
    KeyedSubtree(
      key: UniqueKey(),
      child: _app(
        reader,
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 32,
                children: [
                  for (final MapEntry(:key, :value) in parts.entries)
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: KeyedSubtree(key: ValueKey(key), child: value),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Runs [check] for both readers, at 100% and 200% text, on each width.
Future<void> _everywhere(
  WidgetTester tester,
  Map<String, Widget> Function(_Reader) parts,
  Future<void> Function(_Reader reader, String at) check,
) async {
  await tester.runAsync(_loadFonts);
  // A test draws a shadow as a hard shape unless it is told otherwise; here it
  // is a blur, as in an app, so it is not taken for an edge.
  debugDisableShadows = false;
  try {
    for (final width in const [390.0, 820.0, 1440.0]) {
      for (final scale in const [1.0, 2.0]) {
        for (final reader in _Reader.values) {
          await _show(
            tester,
            parts(reader),
            reader: reader,
            scale: scale,
            width: width,
          );
          final at = '${reader.name} ${scale}x at $width';
          expect(tester.takeException(), isNull, reason: at);
          await check(reader, at);
        }
      }
    }
  } finally {
    debugDisableShadows = true;
  }
}

/// Words a part paints: their picture, where it goes and what clips it.
typedef _Words = ({ui.Picture picture, Size size, Matrix4 place, Rect? clip});

/// Words' letters as they are drawn, and what clips them.
typedef _Letters = ({Rect ink, Rect? clip});

/// Keeps the words and the shapes a part paints.
class _Canvas extends TestRecordingCanvas {
  final words = <_Words>[];
  final shapes = <Rect>[];
  final _saved = <(Matrix4, Rect?)>[];
  var _place = Matrix4.identity();
  Rect? _clip;

  void _push() => _saved.add((_place.clone(), _clip));

  void _narrow(Rect rect) {
    final to = MatrixUtils.transformRect(_place, rect);
    _clip = _clip?.intersect(to) ?? to;
  }

  void _shape(Rect rect, Paint paint) {
    // A blurred shadow, a shade of light or a faint wash is no edge.
    final soft = paint.maskFilter != null || paint.shader != null;
    if (soft || paint.color.a < .3) return;
    final line = paint.style == PaintingStyle.stroke ? paint.strokeWidth : 0.0;
    shapes.add(MatrixUtils.transformRect(_place, rect.inflate(line / 2)));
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
  int getSaveCount() => _saved.length + 1;

  @override
  void restoreToCount(int count) {
    while (getSaveCount() > count) {
      restore();
    }
  }

  @override
  void clipRect(
    Rect rect, {
    ui.ClipOp clipOp = ui.ClipOp.intersect,
    bool doAntiAlias = true,
  }) {
    if (clipOp == ui.ClipOp.intersect) _narrow(rect);
  }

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
  void drawRect(Rect rect, Paint paint) => _shape(rect, paint);

  @override
  void drawRRect(RRect rrect, Paint paint) => _shape(rrect.outerRect, paint);

  @override
  void drawDRRect(RRect outer, RRect inner, Paint paint) {
    _shape(outer.outerRect, paint);
    _shape(inner.outerRect, paint);
  }

  @override
  void drawPath(Path path, Paint paint) => _shape(path.getBounds(), paint);

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) => _shape(
    Rect.fromPoints(p1, p2).inflate(paint.strokeWidth / 2),
    Paint()..color = paint.color,
  );

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    final lines = paragraph.computeLineMetrics();
    if (lines.every((line) => line.width < 1)) return;
    final left = lines.map((line) => line.left).reduce(math.min);
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(2)
      ..drawParagraph(paragraph, Offset(20 - left, 20));
    words.add((
      picture: recorder.endRecording(),
      size: Size(paragraph.longestLine + 40, paragraph.height + 40),
      place: _place.multiplied(
        Matrix4.translationValues(offset.dx + left - 20, offset.dy - 20, 0),
      ),
      clip: _clip,
    ));
  }
}

/// Paints every layer on the one canvas.
class _Context extends TestRecordingPaintingContext {
  _Context(super.canvas);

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

RenderBox _box(WidgetTester tester, String name) =>
    tester.renderObject<RenderBox>(find.byKey(ValueKey(name)));

/// The letters and the shapes the part called [name] paints, in its own frame.
Future<({List<_Letters> letters, List<Rect> shapes})> _paintOf(
  WidgetTester tester,
  String name,
) async {
  final canvas = _Canvas();
  _box(tester, name).paint(_Context(canvas), Offset.zero);
  final letters = <_Letters>[];
  await tester.runAsync(() async {
    for (final words in canvas.words) {
      final width = (words.size.width * 2).ceil();
      final height = (words.size.height * 2).ceil();
      final image = await words.picture.toImage(width, height);
      final pixels = (await image.toByteData())!.buffer.asUint8List();
      image.dispose();
      words.picture.dispose();
      var (left, top, right, bottom) = (width, height, 0, 0);
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          if (pixels[(y * width + x) * 4 + 3] < 60) continue;
          left = math.min(left, x);
          right = math.max(right, x + 1);
          top = math.min(top, y);
          bottom = y + 1;
        }
      }
      if (right == 0) continue;
      final ink = Rect.fromLTRB(left / 2, top / 2, right / 2, bottom / 2);
      letters.add((
        ink: MatrixUtils.transformRect(words.place, ink),
        clip: words.clip,
      ));
    }
  });
  return (letters: letters, shapes: canvas.shapes);
}

/// Expects the part called [name] to show every letter whole: nothing clips
/// one above or below, and none runs over the edge of the surface it is on.
Future<void> _expectWhole(WidgetTester tester, String name, String at) async {
  final (:letters, :shapes) = await _paintOf(tester, name);
  final size = _box(tester, name).size;
  expect(letters, isNotEmpty, reason: at);
  for (final (:ink, :clip) in letters) {
    if (clip != null && !clip.overlaps(ink)) continue;
    expect(
      math.max(
        (clip?.top ?? ink.top) - ink.top,
        ink.bottom - (clip?.bottom ?? ink.bottom),
      ),
      lessThan(.75),
      reason: '$at: $name cuts letters $ink at $clip',
    );
    expect(
      math.max(-ink.top, ink.bottom - size.height),
      lessThan(.75),
      reason: '$at: letters $ink run out of $name, $size',
    );
    for (final edge in shapes) {
      final holds =
          edge.height > 5 &&
          edge.width < size.width + 2 &&
          edge.left < ink.left + 2 &&
          edge.right > ink.right - 2 &&
          edge.top < ink.center.dy &&
          edge.bottom > ink.center.dy;
      if (!holds) continue;
      expect(
        math.max(edge.top - ink.top, ink.bottom - edge.bottom),
        lessThan(.75),
        reason: '$at: letters $ink cross the edge $edge in $name',
      );
    }
  }
}

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
    view.first.devicePixelRatio = 1;
  });
  tearDown(() {
    final platform = TestWidgetsFlutterBinding.instance.platformDispatcher;
    platform.clearAllTestValues();
    platform.views.first.reset();
  });

  // At the touch density and at a desk's.
  const platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.macOS,
  });

  testWidgets('a control shows every letter whole', variant: platforms, (
    tester,
  ) async {
    await _everywhere(
      tester,
      (r) => {
        for (final MapEntry(:key, :value) in _controls.entries) key: value(r),
      },
      (reader, at) async {
        for (final name in _controls.keys) {
          await _expectWhole(tester, name, at);
        }
      },
    );
  });

  testWidgets('a control follows the text size while it is up', (tester) async {
    await tester.runAsync(_loadFonts);
    Map<String, double> heights() => {
      for (final name in _controls.keys) name: _box(tester, name).size.height,
    };
    for (final reader in _Reader.values) {
      final parts = {
        for (final MapEntry(:key, :value) in _controls.entries)
          key: value(reader),
      };
      await _show(tester, parts, reader: reader);
      final small = heights();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await _settle(tester);
      final grown = heights();
      await _show(tester, parts, reader: reader, scale: 2);
      expect(grown, heights(), reason: reader.name);
      tester.platformDispatcher.textScaleFactorTestValue = 1;
      await _settle(tester);
      expect(heights(), small, reason: reader.name);
    }
  });

  for (final MapEntry(key: name, value: part) in _rulers.entries) {
    testWidgets('ruler, $name: the needle stands clear of it', (tester) async {
      await _everywhere(tester, (r) => {name: part(r)}, (reader, at) async {
        final (:letters, :shapes) = await _paintOf(tester, name);
        final middle = _box(tester, name).size.width / 2;
        // The picked number: the lowest words at the ruler's middle.
        final number = [
          for (final (:ink, clip: _) in letters)
            if ((ink.center.dx - middle).abs() < 14) ink,
        ].reduce((a, b) => a.center.dy > b.center.dy ? a : b);
        for (final shape in shapes) {
          final needle =
              shape.width < 40 && (shape.center.dx - middle).abs() < 8;
          if (!needle || shape.top > number.bottom) continue;
          expect(
            shape.bottom,
            lessThan(number.top),
            reason: '$at: the needle $shape meets the number $number',
          );
        }
      });
    });
  }

  testWidgets('scatter: the labels along its foot keep one step', (
    tester,
  ) async {
    /// The middles of the labels along the chart's foot.
    Future<List<double>> foot() async {
      final (:letters, shapes: _) = await _paintOf(tester, 'scatter');
      final rows = <int, List<double>>{};
      for (final (:ink, clip: _) in letters) {
        rows.putIfAbsent((ink.bottom / 8).round(), () => []).add(ink.center.dx);
      }
      // The lowest row of three labels or more.
      final low = [
        for (final MapEntry(:key, :value) in rows.entries)
          if (value.length > 2) key,
      ].fold(-1, math.max);
      return (rows[low] ?? [])..sort();
    }

    var read = 0;
    await _everywhere(tester, (r) => {'scatter': _scatter(r)}, (
      reader,
      at,
    ) async {
      final middles = await foot();
      if (middles.isEmpty) return;
      read++;
      final steps = [
        for (var i = 1; i < middles.length; i++) middles[i] - middles[i - 1],
      ];
      expect(
        steps.reduce(math.max) / steps.reduce(math.min),
        lessThan(1.4),
        reason: '$at: the labels stand at $middles',
      );
    });
    expect(read, greaterThan(2));
  });
}
