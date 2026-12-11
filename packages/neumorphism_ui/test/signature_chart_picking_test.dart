import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart' show RawChart, RawChartTable;

Widget _app(Widget chart, {TextDirection direction = TextDirection.ltr}) =>
    NeumorphicApp(
      brightness: Brightness.light,
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: 420,
            child: SingleChildScrollView(child: chart),
          ),
        ),
      ),
    );

String? _said(WidgetTester tester, String name) =>
    tester.getSemantics(find.bySemanticsLabel(name)).value;

Future<void> _showTable(WidgetTester tester, String label) async {
  final node = tester.getSemantics(find.bySemanticsLabel(label));
  final id = CustomSemanticsAction.getIdentifier(
    const CustomSemanticsAction(label: 'Show data table'),
  );
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    node.id,
    SemanticsAction.customAction,
    id,
  );
  await tester.pumpAndSettle();
}

Future<void> _keys(WidgetTester tester, LogicalKeyboardKey key, int n) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  for (var i = 0; i < n; i++) {
    await tester.sendKeyEvent(key);
  }
  await tester.pumpAndSettle();
}

// A tap on the plot under a label's middle.
Future<void> _tapUnder(WidgetTester tester, String label) async {
  final plot = tester.getRect(find.byType(RawChart));
  await tester.tapAt(
    Offset(tester.getCenter(find.text(label)).dx, plot.center.dy),
  );
  await tester.pumpAndSettle();
}

const _columns = SizedBox(
  height: 300,
  child: NeumorphicColumnBars(
    values: [6.5, 8, 7.25, 3, 0, 0, 1.5],
    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    now: 3,
    forecast: 5.5,
    semanticLabel: 'Hours',
  ),
);

const _twoWay = NeumorphicTwoWayBars(
  above: [.6, .5, 1.1, .9, .3, .7, 1.2, .4, .2],
  below: {1: .3, 4: .5, 6: .2},
  slots: 12,
  now: 8.5,
  labels: {0: '00', 4: '04', 8: '08'},
  names: ['00:00', '01:00', '02:00', '03:00', '04:00', '05:00'],
  nowLabel: '08:30',
  peak: '1.2',
  keys: [
    NeumorphicLegendItem('Used'),
    NeumorphicLegendItem('Made', kind: NeumorphicLegendSwatch.live),
  ],
  semanticLabel: 'Energy today',
);

String _hh(double x) => '${x.round().toString().padLeft(2, '0')}:00';

const _stepLine = NeumorphicStepLine(
  readings: [(0, 18.6), (4, 18.0), (8, 19.4), (12, 17.6), (16, 19.8), (20, 21)],
  steps: [(0, 17), (6.5, 20.5), (22, 17), (24, 17)],
  now: 20,
  xMax: 24,
  yMin: 16,
  yMax: 22,
  yTicks: [17, 19, 21],
  yLabel: '°',
  xLabels: [(0, '00'), (12, '12'), (24, '24')],
  formatX: _hh,
  keys: [
    NeumorphicLegendItem('Reading', kind: NeumorphicLegendSwatch.line),
    NeumorphicLegendItem('Set', kind: NeumorphicLegendSwatch.live),
  ],
  semanticLabel: 'Temperature',
  note: 'Holding 20.5°',
);

const _shares = NeumorphicShareBars(
  title: 'Storage',
  semanticLabel: 'Disk use',
  rows: [
    NeumorphicShare('Photos', '9.4 GB', .53),
    NeumorphicShare('Apps', '5.1 GB', .29),
    NeumorphicShare('Mail', '3.1 GB', .18),
  ],
);

void main() {
  group('column bars', () {
    testWidgets('the keys step the days and say each; the readout shows the '
        'value whole', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_columns));
      await tester.pumpAndSettle();
      await _keys(tester, LogicalKeyboardKey.arrowRight, 1);
      expect(_said(tester, 'Hours'), 'Mon, Hours: 6.5');
      expect(find.text('Mon\n6.5'), findsOneWidget);
      await _keys(tester, LogicalKeyboardKey.arrowRight, 1);
      expect(_said(tester, 'Hours'), 'Tue, Hours: 8');
      semantics.dispose();
    });

    testWidgets('a tap picks the day under it, mirrored right to left', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_columns));
      await tester.pumpAndSettle();
      await _tapUnder(tester, 'Sun');
      expect(_said(tester, 'Hours'), 'Sun, Hours: 1.5');
      await tester.pumpWidget(_app(_columns, direction: TextDirection.rtl));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('Mon')).dx,
        greaterThan(tester.getCenter(find.text('Sun')).dx),
      );
      await _tapUnder(tester, 'Mon');
      expect(_said(tester, 'Hours'), 'Mon, Hours: 6.5');
      semantics.dispose();
    });

    testWidgets('the values open as a table on request', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_columns));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsNothing);
      await _showTable(tester, 'Hours');
      expect(find.byType(RawChartTable), findsOneWidget);
      semantics.dispose();
    });
  });

  group('two-way bars', () {
    testWidgets('the keys step the hours; Up and Down switch what is said', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_twoWay));
      await tester.pumpAndSettle();
      await _keys(tester, LogicalKeyboardKey.arrowRight, 2);
      expect(_said(tester, 'Energy today'), '01:00, Used: 0.5');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_said(tester, 'Energy today'), '01:00, Made: 0.3');
      semantics.dispose();
    });

    testWidgets('a tap picks the hour under it; the table opens on request', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_twoWay));
      await tester.pumpAndSettle();
      await _tapUnder(tester, '04');
      expect(_said(tester, 'Energy today'), startsWith('04:00'));
      await _showTable(tester, 'Energy today');
      expect(find.byType(RawChartTable), findsOneWidget);
      // Past the names, a slot keeps its label, or its number.
      expect(find.text('08'), findsWidgets);
      expect(find.text('9'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('step line', () {
    testWidgets('says its note, then each reading with the set point there', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_stepLine));
      await tester.pumpAndSettle();
      expect(_said(tester, 'Temperature'), 'Holding 20.5°');
      await _keys(tester, LogicalKeyboardKey.arrowRight, 3);
      expect(_said(tester, 'Temperature'), '08:00, Reading: 19.4°');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(_said(tester, 'Temperature'), '08:00, Set: 20.5°');
      semantics.dispose();
    });

    testWidgets('a tap picks the reading under it, mirrored right to left', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(_app(_stepLine, direction: direction));
        await tester.pumpAndSettle();
        await _tapUnder(tester, '12');
        expect(_said(tester, 'Temperature'), contains('Reading: 17.6°'));
      }
      await _showTable(tester, 'Temperature');
      expect(find.byType(RawChartTable), findsOneWidget);
      semantics.dispose();
    });
  });

  group('share bars', () {
    testWidgets('Up and Down step the rows and say each share', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_shares));
      await tester.pumpAndSettle();
      await _keys(tester, LogicalKeyboardKey.arrowDown, 2);
      expect(_said(tester, 'Disk use'), 'Apps, 5.1 GB, Share: 29%');
      semantics.dispose();
    });

    testWidgets('a tap picks the row under it; a drag scrolls the page', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const Column(children: [_shares, SizedBox(height: 2000)])),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mail'));
      await tester.pumpAndSettle();
      expect(_said(tester, 'Disk use'), 'Mail, 3.1 GB, Share: 18%');
      final before = tester.getTopLeft(find.text('Photos')).dy;
      await tester.drag(find.text('Apps'), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Photos')).dy, lessThan(before - 100));
      semantics.dispose();
    });
  });

  testWidgets('in a tall box the columns fill the well, with no empty band '
      'over the top gridline', (tester) async {
    Future<(Rect, Rect, Rect)> plotIn(double height) async {
      await tester.pumpWidget(
        _app(
          SizedBox(
            height: height,
            child: const NeumorphicColumnBars(
              values: [6.5, 8, 7.25, 3, 0, 0, 1.5],
              labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
              semanticLabel: 'Hours',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byType(NeumorphicColumnBars)),
        tester.getRect(find.byType(RawChart)),
        tester.getRect(find.text('8')),
      );
    }

    final (_, short, shortTop) = await plotIn(300);
    final (box, tall, tallTop) = await plotIn(760);
    expect(tall.height, greaterThan(short.height + 400));
    expect(tall.top - box.top, lessThan(40));
    // The top gridline stands as far under the plot's top either way.
    expect(
      tallTop.top - tall.top,
      moreOrLessEquals(shortTop.top - short.top, epsilon: 0.5),
    );
  });
}
