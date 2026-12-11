// Round B part 2 in Cyberdeck (looks 5.2.0 on ui_core 3.5.0): the gauge's
// one node, its zones and its arc right to left; the heatmap's summary,
// keys past an empty cell, hover, right to left and a tap left to a card;
// the scatter's nearest picking, Up and Down between series, its readout,
// right to left; large text for each.
// ignore_for_file: avoid_dynamic_calls
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawChartDetails, RawHeatmapDetails, RawWidgetsLocalizations;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 420,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CyberdeckApp(
      debugShowCheckedModeBanner: false,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

SemanticsData _node(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

// The look's own painter of a part: its details and its colours.
dynamic _painter(WidgetTester tester, String type) => tester
    .widget<CustomPaint>(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter.runtimeType.toString() == type,
      ),
    )
    .painter;

Widget _gauge(double value, {bool zoned = true}) => CyberdeckGauge(
  value: value,
  max: 100,
  low: zoned ? 60 : null,
  high: zoned ? 85 : null,
  optimum: zoned ? 0 : null,
  label: 'Storage',
  valueFormat: const RawChartValueFormat(suffix: ' GB'),
);

const _rows = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
const _columns = ['9 AM', '11 AM', '1 PM', '3 PM', '5 PM'];
const _values = <List<double?>>[
  [4, 1, 2, 5, 3],
  [0, 3, 1, 6, 2],
  [2, 5, 3, 4, 1],
  [1, 2, 0, 5, 4],
  [3, 6, 2, 1, null],
];

Widget _heatmap({
  RawChartInteraction interaction = RawChartInteraction.tapAndDrag,
}) => CyberdeckHeatmap(
  semanticLabel: 'Commits',
  rowLabels: _rows,
  columnLabels: _columns,
  values: _values,
  interaction: interaction,
);

const _pets = [
  RawChartSeries(
    label: 'Cats',
    points: [
      RawChartPoint(1.2, 3.6),
      RawChartPoint(2.6, 4.4),
      RawChartPoint(4.1, 4.9),
      RawChartPoint(6.5, 5.2),
      RawChartPoint(9, 4.6),
    ],
  ),
  RawChartSeries(
    label: 'Dogs',
    points: [
      RawChartPoint(0.8, 8.5),
      RawChartPoint(2, 21),
      RawChartPoint(3.5, 18.4),
      RawChartPoint(5.2, 27.3),
      RawChartPoint(7.8, 24.1),
      RawChartPoint(10.5, 19.6),
    ],
  ),
];

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  group('the gauge', () {
    testWidgets('is one node: its name and its reading', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _gauge(72));
      final data = _node(tester, find.byType(CyberdeckGauge));
      expect(data.label, 'Storage');
      expect(data.value, '72 GB');
      // Display only: nothing in it takes the focus.
      expect(
        find.descendant(
          of: find.byType(CyberdeckGauge),
          matching: find.byType(Focus),
        ),
        findsNothing,
      );
      // A reading past the scale is held at its end.
      await _pump(tester, _gauge(130));
      expect(_node(tester, find.byType(CyberdeckGauge)).value, '100 GB');
      handle.dispose();
    });

    testWidgets('takes the zone\'s colour, the accent without zones', (
      tester,
    ) async {
      Color fill() => _painter(tester, '_GaugePainter').fill as Color;
      late Color accent, success, danger;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            final c = CyberdeckTheme.of(context).colors;
            accent = c.fill;
            success = c.success;
            danger = c.danger;
            return _gauge(40);
          },
        ),
      );
      expect(fill(), success);
      await _pump(tester, _gauge(72));
      expect(fill(), isNot(anyOf(success, danger, accent)));
      await _pump(tester, _gauge(92));
      expect(fill(), danger);
      await _pump(tester, _gauge(72, zoned: false));
      expect(fill(), accent);
    });

    testWidgets('runs the other way right to left', (tester) async {
      await _pump(tester, _gauge(72));
      final ltr = _painter(tester, '_GaugePainter').details as RawGaugeDetails;
      expect(ltr.sweepAngle, greaterThan(0));
      await _pump(tester, _gauge(72), direction: TextDirection.rtl);
      final rtl = _painter(tester, '_GaugePainter').details as RawGaugeDetails;
      expect(rtl.sweepAngle, lessThan(0));
      expect(rtl.valueAngle, isNot(ltr.valueAngle));
    });

    testWidgets('keeps its reading inside at 200% text', (tester) async {
      await _pump(tester, _gauge(72), textScale: 2);
      expect(tester.takeException(), isNull);
      final gauge = tester.getRect(find.byType(CyberdeckGauge));
      final reading = tester.getRect(find.text('72 GB'));
      expect(gauge.contains(reading.center), isTrue);
    });
  });

  group('the heatmap', () {
    testWidgets('says its name and its data in a sentence', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _heatmap());
      final data = _node(tester, find.bySemanticsLabel(RegExp('Commits')));
      expect(data.label, contains('Commits'));
      expect('${data.label} ${data.value}', contains('24'));
      handle.dispose();
    });

    testWidgets('the keys move a cell at a time, past an empty one', (
      tester,
    ) async {
      RawHeatmapCell? picked;
      await _pump(
        tester,
        CyberdeckHeatmap(
          semanticLabel: 'Commits',
          rowLabels: _rows,
          columnLabels: _columns,
          values: _values,
          onActiveCellChanged: (cell) => picked = cell,
        ),
      );
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(picked, const RawHeatmapCell(0, 0));
      expect(
        find.textContaining(RegExp('Mon, 9 AM: 4', caseSensitive: false)),
        findsOneWidget,
      );
      await _key(tester, LogicalKeyboardKey.end);
      expect(picked, const RawHeatmapCell(0, 4));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await _key(tester, LogicalKeyboardKey.end);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      // Friday at 5 PM has no value: the grid's last is Friday at 3 PM.
      expect(picked, const RawHeatmapCell(4, 3));
      expect(
        find.textContaining(RegExp('Fri, 3 PM: 1', caseSensitive: false)),
        findsOneWidget,
      );
      await _key(tester, LogicalKeyboardKey.escape);
      expect(picked, isNull);
    });

    testWidgets('a mouse reads the cell under it', (tester) async {
      await _pump(tester, _heatmap());
      final details =
          _painter(tester, '_HeatPainter').details as RawHeatmapDetails;
      final box = tester.getTopLeft(find.byType(CyberdeckHeatmap));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(
        box + details.cellRect(const RawHeatmapCell(1, 3)).center,
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp('Tue, 3 PM: 6', caseSensitive: false)),
        findsOneWidget,
      );
      await mouse.removePointer();
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp('Tue, 3 PM: 6', caseSensitive: false)),
        findsNothing,
      );
    });

    testWidgets('puts the first column at the right, right to left', (
      tester,
    ) async {
      await _pump(tester, _heatmap(), direction: TextDirection.rtl);
      final d = _painter(tester, '_HeatPainter').details as RawHeatmapDetails;
      expect(
        d.cellRect(const RawHeatmapCell(0, 0)).left,
        greaterThan(d.cellRect(const RawHeatmapCell(0, 4)).left),
      );
      // The rows' names stand at the right: the room for them is there.
      expect(d.size.width - d.grid.right, greaterThan(d.grid.left));
    });

    testWidgets('leaves a tap to its card with dragOnly', (tester) async {
      var opened = 0;
      await _pump(
        tester,
        GestureDetector(
          onTap: () => opened++,
          child: _heatmap(interaction: RawChartInteraction.dragOnly),
        ),
      );
      await tester.tap(find.byType(CyberdeckHeatmap));
      await tester.pumpAndSettle();
      expect(opened, 1);
    });

    testWidgets('grows its labels at 200% text without overflow', (
      tester,
    ) async {
      await _pump(tester, _heatmap(), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text('6'), findsOneWidget);
    });
  });

  group('the scatter', () {
    testWidgets('says its name, picks with the keys between series', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      RawChartPointRef? picked;
      await _pump(
        tester,
        CyberdeckScatter(
          semanticLabel: 'Age and weight',
          series: _pets,
          onActivePointChanged: (ref) => picked = ref,
        ),
      );
      expect(
        _node(tester, find.bySemanticsLabel(RegExp('Age and weight'))).label,
        contains('Age and weight'),
      );
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(picked, const RawChartPointRef(0, 0));
      expect(find.textContaining('3.6'), findsWidgets);
      // Up and Down go to the other series at its point nearest along x.
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(picked?.series, 1);
      expect(picked?.index, 0);
      expect(find.textContaining('8.5'), findsWidgets);
      handle.dispose();
    });

    testWidgets('a mouse picks the nearest point in both directions', (
      tester,
    ) async {
      RawChartPointRef? picked;
      await _pump(
        tester,
        CyberdeckScatter(
          semanticLabel: 'Age and weight',
          series: _pets,
          onActivePointChanged: (ref) => picked = ref,
        ),
      );
      final d = _painter(tester, '_ScatterPainter').details as RawChartDetails;
      final origin = tester.getTopLeft(
        find
            .byWidgetPredicate(
              (w) =>
                  w is CustomPaint &&
                  w.painter.runtimeType.toString() == '_ScatterPainter',
            )
            .first,
      );
      // Just above the cat at 2.6: the dog at 2 is nearer along x, the cat
      // is nearer in both directions.
      final cat = d.positionOf(const RawChartPointRef(0, 1));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(origin + cat + const Offset(0, -6));
      await tester.pumpAndSettle();
      expect(picked, const RawChartPointRef(0, 1));
      await mouse.removePointer();
    });

    testWidgets('grows to the left, right to left', (tester) async {
      await _pump(
        tester,
        const CyberdeckScatter(semanticLabel: 'Age and weight', series: _pets),
        direction: TextDirection.rtl,
      );
      final d = _painter(tester, '_ScatterPainter').details as RawChartDetails;
      expect(
        d.positionOf(const RawChartPointRef(0, 0)).dx,
        greaterThan(d.positionOf(const RawChartPointRef(0, 4)).dx),
      );
    });

    testWidgets('names its series and fits at 200% text', (tester) async {
      await _pump(
        tester,
        const CyberdeckScatter(semanticLabel: 'Age and weight', series: _pets),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        find.textContaining(RegExp('Cats', caseSensitive: false)),
        findsOneWidget,
      );
      expect(
        find.textContaining(RegExp('Dogs', caseSensitive: false)),
        findsOneWidget,
      );
    });
  });
}
