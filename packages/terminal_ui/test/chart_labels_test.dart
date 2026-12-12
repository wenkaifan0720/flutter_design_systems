// The words on a chart at a phone's width: long duration names along an axis
// never stand on each other or past the chart's sides, at 100% and 200% text
// and in both reading directions; a long series name stays inside its key;
// and a font that arrives after the first layout moves the words to where a
// fresh layout puts them.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A duration as a German reader's app writes it.
String _time(double minutes) {
  final (h, m) = (minutes.round() ~/ 60, minutes.round() % 60);
  if (h == 0) return '$m min';
  return m == 0 ? '$h h' : '$h h $m min';
}

class _TimeFormat extends RawChartValueFormat {
  const _TimeFormat();

  @override
  String format(
    double value,
    RawWidgetsLocalizations l, {
    int? fractionDigits,
  }) => _time(value);
}

const _long = 'Quarterly field recording and community workshop programme';

const _first = <double>[35, 80, 55, 120, 95, 140, 60];

const _second = <double>[25, 60, 75, 90, 110, 70, 130];

final _names = [for (var m = 20; m <= 140; m += 20) _time(m.toDouble())];

const _points = [
  RawChartSeries(
    label: _long,
    points: [
      RawChartPoint(45, 40),
      RawChartPoint(60, 50),
      RawChartPoint(90, 75),
      RawChartPoint(120, 110),
    ],
  ),
  RawChartSeries(
    label: 'Workshopreihe',
    points: [
      RawChartPoint(30, 30),
      RawChartPoint(90, 105),
      RawChartPoint(120, 150),
    ],
  ),
];

const _days = [
  'Montag',
  'Dienstag',
  'Mittwoch',
  'Donnerstag',
  'Freitag',
  'Samstag',
  'Sonntag',
];

final _hours = [
  for (var h = 7; h < 19; h++) '${h.toString().padLeft(2, '0')}:00',
];

final _cells = [
  for (var day = 0; day < 7; day++)
    [for (var hour = 0; hour < 12; hour++) (day * hour % 5) * 15.0],
];

final _charts = <String, Widget Function()>{
  'scatter chart': () => const TermScatterChart(
    semanticLabel: 'Times',
    series: _points,
    formatX: _time,
    formatY: _time,
  ),
  'heatmap': () => TermHeatmap(
    semanticLabel: 'Hours',
    rowLabels: _days,
    columnLabels: _hours,
    values: _cells,
    valueFormat: const _TimeFormat(),
  ),
  'line chart': () => TermLineChart(
    semanticLabel: 'Times',
    series: const [
      TermSeries(label: _long, values: _first),
      TermSeries(label: 'Workshopreihe', values: _second),
    ],
    xLabels: (_names.first, _names.last),
  ),
  'bar chart': () => TermBarChart(
    semanticLabel: 'Times',
    bars: [for (final (i, c) in _names.indexed) (c, _first[i])],
  ),
};

/// The charts with no names along an axis.
final _others = <String, Widget Function()>{
  'sparkline': () =>
      const TermSparkline(values: _first, semanticLabel: 'Trend'),
  'gauge': () => const TermGauge(
    value: 95,
    max: 140,
    low: 40,
    high: 120,
    label: _long,
    valueFormat: _TimeFormat(),
  ),
};

/// [child] in the app, at [scale] times the text.
Widget _host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) => TermApp(
  key: UniqueKey(),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Directionality(textDirection: direction, child: child),
    ),
  ),
);

/// The charts called [names] in a column, 326 wide: a card on a phone.
Widget _page(
  Iterable<String> names, {
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) => _host(
  SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          for (final name in names)
            RepaintBoundary(key: ValueKey(name), child: _charts[name]!()),
        ],
      ),
    ),
  ),
  direction: direction,
  scale: scale,
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

/// A painted line of words: its ink, and the transform that places it.
typedef _Words = ({Matrix4 place, Rect ink});

extension on _Words {
  Rect get bounds => MatrixUtils.transformRect(place, ink);

  /// Whether the two inks meet, turned or not: they do when neither's own
  /// frame parts them.
  bool meets(_Words other) => _reaches(this, other) && _reaches(other, this);

  static bool _reaches(_Words a, _Words b) => a.ink
      .deflate(.5)
      .overlaps(
        MatrixUtils.transformRect(
          Matrix4.inverted(a.place).multiplied(b.place),
          b.ink,
        ),
      );
}

/// Keeps where each line of words is painted.
class _WordCanvas extends TestRecordingCanvas {
  final words = <_Words>[];
  final _saved = <Matrix4>[];
  var _place = Matrix4.identity();

  @override
  void save() {
    _saved.add(_place.clone());
    super.save();
  }

  @override
  void saveLayer(Rect? bounds, Paint paint) {
    _saved.add(_place.clone());
    super.saveLayer(bounds, paint);
  }

  @override
  void restore() {
    _place = _saved.removeLast();
    super.restore();
  }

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
      // A heatmap's cells are glyphs, not words.
      final range = paragraph.getLineBoundary(const TextPosition(offset: 0));
      if (range.end - range.start <= 2) continue;
      // The letters' own height, inside the line's.
      words.add((
        place: _place.clone(),
        ink: Rect.fromLTRB(
          offset.dx + line.left,
          offset.dy + line.baseline - line.ascent * .75,
          offset.dx + line.left + line.width,
          offset.dy + line.baseline + line.descent * .4,
        ),
      ));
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
}

RenderBox _box(WidgetTester tester, String name) =>
    tester.renderObject<RenderBox>(find.byKey(ValueKey(name)));

/// Every line of words the chart called [name] paints, in its own frame.
List<_Words> _wordsOf(WidgetTester tester, String name) {
  final canvas = _WordCanvas();
  _box(tester, name).paint(_WordContext(canvas), Offset.zero);
  return canvas.words;
}

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
    view.first
      ..physicalSize = const Size(390, 1600)
      ..devicePixelRatio = 1;
  });
  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views;
    (view.first).reset();
  });

  // First: a font loads once in a test's process, and here it loads after the
  // charts are laid out.
  testWidgets('a font that arrives late moves the words', (tester) async {
    Map<String, List<Rect>> places() => {
      for (final name in _charts.keys)
        name: [for (final words in _wordsOf(tester, name)) words.bounds],
    };
    await tester.pumpWidget(_page(_charts.keys));
    await _settle(tester);
    await tester.runAsync(termLoadFonts);
    await _settle(tester);
    final late = places();
    await tester.pumpWidget(_page(_charts.keys));
    await _settle(tester);
    final fresh = places();
    for (final name in _charts.keys) {
      expect(late[name], fresh[name], reason: name);
    }
  });

  testWidgets('a heatmap with no room for its cells still draws', (
    tester,
  ) async {
    await tester.runAsync(termLoadFonts);
    tester.view.physicalSize = const Size(184, 1600);
    await tester.pumpWidget(_page(['heatmap'], scale: 2));
    expect(tester.takeException(), isNull);
  });

  for (final name in _charts.keys) {
    testWidgets('$name: words apart and inside it', (tester) async {
      await tester.runAsync(termLoadFonts);
      for (final scale in const [1.0, 2.0]) {
        for (final direction in TextDirection.values) {
          final at = '${direction.name} at ${scale}x';
          await tester.pumpWidget(
            _page([name], direction: direction, scale: scale),
          );
          await _settle(tester);
          expect(tester.takeException(), isNull, reason: at);
          final width = _box(tester, name).size.width;
          final words = _wordsOf(tester, name);
          expect(words, isNotEmpty);
          for (final (i, one) in words.indexed) {
            expect(one.bounds.left, greaterThan(-1), reason: at);
            expect(one.bounds.right, lessThan(width + 1), reason: at);
            for (final other in words.skip(i + 1)) {
              expect(
                one.meets(other),
                isFalse,
                reason: '$at: ${one.bounds} and ${other.bounds}',
              );
            }
          }
        }
      }
    });
  }

  testWidgets("a scatter's points carry a cell's weight", (tester) async {
    await tester.runAsync(termLoadFonts);
    const chart = TermScatterChart(
      semanticLabel: 'Times',
      series: [
        RawChartSeries(
          label: 'One',
          points: [RawChartPoint(1, 1), RawChartPoint(2, 3)],
        ),
      ],
    );
    late TermGrid grid;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) {
            grid = context.termGrid;
            return const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 326, child: chart),
            );
          },
        ),
      ),
    );
    await _settle(tester);
    final marks = <Size>[];
    expect(
      find.descendant(
        of: find.byWidget(chart),
        matching: find.byType(CustomPaint),
      ),
      paints..everything((method, arguments) {
        if (method == #drawRect) marks.add((arguments.first as Rect).size);
        return true;
      }),
    );
    expect(marks, hasLength(2));
    for (final mark in marks) {
      expect(mark.width, moreOrLessEquals(grid.cellWidth));
      expect(mark.height, moreOrLessEquals(grid.lineHeight / 2));
    }
  });

  // Its shadows and glows aside: they fall on what stands round it.
  group('paints inside its box:', () {
    for (final MapEntry(key: name, value: chart) in {
      ..._charts,
      ..._others,
    }.entries) {
      testWidgets(name, (tester) async {
        await tester.runAsync(termLoadFonts);
        const round = 40.0;
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            _host(
              Align(
                alignment: Alignment.topLeft,
                child: SingleChildScrollView(
                  child: RepaintBoundary(
                    key: const ValueKey('round'),
                    child: Padding(
                      padding: const EdgeInsets.all(round),
                      child: SizedBox(width: 310, child: chart()),
                    ),
                  ),
                ),
              ),
              direction: direction,
            ),
          );
          await _settle(tester);
          final outside = await tester.runAsync(() async {
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('round')),
            );
            final box = (Offset.zero & boundary.size).deflate(round);
            final image = await boundary.toImage();
            final bytes = await image.toByteData();
            var most = 0.0;
            for (var y = 0; y < image.height; y++) {
              for (var x = 0; x < image.width; x++) {
                if (bytes!.getUint8((y * image.width + x) * 4 + 3) < 128) {
                  continue;
                }
                for (final out in [
                  box.left - x,
                  box.top - y,
                  x + 1 - box.right,
                  y + 1 - box.bottom,
                ]) {
                  if (out > most) most = out;
                }
              }
            }
            image.dispose();
            return most;
          });
          // A pixel for the edge's antialiasing.
          expect(outside, lessThan(1.6), reason: direction.name);
        }
      });
    }
  });

  group('in a box of any size, down to nothing,', () {
    for (final MapEntry(key: name, value: chart) in {
      ..._charts,
      ..._others,
    }.entries) {
      testWidgets('the $name draws what fits', (tester) async {
        for (final scale in const [1.0, 3.0]) {
          for (final side in const [0.0, 1.0, 8.0, 24.0, 48.0, 64.0, 80.0]) {
            for (final (width, height) in [
              (side, null),
              (326.0, side),
              (side, side),
            ]) {
              final box = SizedBox(
                width: width,
                height: height,
                child: chart(),
              );
              await tester.pumpWidget(
                _host(
                  Align(
                    alignment: Alignment.topLeft,
                    child: height == null
                        ? SingleChildScrollView(child: box)
                        : box,
                  ),
                  scale: scale,
                ),
              );
              await tester.pump(const Duration(seconds: 1));
              expect(
                tester.takeException(),
                isNull,
                reason: '$width by $height at $scale times the text',
              );
            }
          }
        }
      });
    }
  });
}
