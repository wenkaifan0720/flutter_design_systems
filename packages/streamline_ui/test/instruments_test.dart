// The pickers, dates, table and charts: value and onChanged, the keyboard,
// what a screen reader hears, no input while disabled, nothing ticking at
// rest, and the marks' contrast.
import 'dart:math' as math;
import 'dart:ui' show CheckedState;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart' show RawChart, RawDataTableSelection;

import 'support.dart';

double _ratio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Future<void> _settled(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(tester.binding.hasScheduledFrame, isFalse, reason: 'it ticks');
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

void main() {
  setUpAll(streamlineLoadFonts);

  group('calendar', () {
    final first = DateTime(2026);
    final last = DateTime(2027, 12, 31);
    final today = DateTime(2026, 11, 20);

    testWidgets('a day is chosen by a tap and by the keyboard', (tester) async {
      DateTime? day = DateTime(2026, 11, 12);
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) => StreamlineCalendar(
              autofocus: true,
              firstDate: first,
              lastDate: last,
              currentDate: today,
              selectedDate: day,
              onDateChanged: (d) => set(() => day = d),
            ),
          ),
        ),
      );
      await _settled(tester);
      await tester.tap(find.text('17'));
      await _settled(tester);
      expect(day, DateTime(2026, 11, 17));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settled(tester);
      expect(day, DateTime(2026, 11, 25));
    });

    testWidgets('a span is two taps; an earlier day starts it again', (
      tester,
    ) async {
      final spans = <StreamlineDateRange>[];
      await tester.pumpWidget(
        host(
          StreamlineCalendar.range(
            firstDate: first,
            lastDate: last,
            currentDate: today,
            onRangeChanged: spans.add,
          ),
        ),
      );
      await tester.tap(find.text('18'));
      await _settled(tester);
      expect(spans, isEmpty);
      await tester.tap(find.text('10'));
      await _settled(tester);
      expect(spans, isEmpty);
      await tester.tap(find.text('18'));
      await _settled(tester);
      expect(spans, [
        StreamlineDateRange(
          start: DateTime(2026, 11, 10),
          end: DateTime(2026, 11, 18),
        ),
      ]);
    });

    testWidgets("a date the app sets is shown, with its month's days", (
      tester,
    ) async {
      Widget at(DateTime d) => host(
        StreamlineCalendar(
          firstDate: first,
          lastDate: last,
          currentDate: today,
          selectedDate: d,
          onDateChanged: (_) {},
        ),
      );
      await tester.pumpWidget(at(DateTime(2026, 11, 12)));
      expect(find.text('November 2026'), findsOneWidget);
      await tester.pumpWidget(at(DateTime(2027, 2, 3)));
      await _settled(tester);
      expect(find.text('February 2027'), findsOneWidget);
    });

    testWidgets('a day that cannot be chosen is not', (tester) async {
      final semantics = tester.ensureSemantics();
      var n = 0;
      await tester.pumpWidget(
        host(
          StreamlineCalendar(
            firstDate: first,
            lastDate: last,
            currentDate: today,
            selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
            onDateChanged: (_) => n++,
          ),
        ),
      );
      await tester.tap(find.text('15'), warnIfMissed: false);
      await _settled(tester);
      expect(n, 0);
      await tester.tap(find.text('16'));
      expect(n, 1);
      semantics.dispose();
    });

    testWidgets('off, its month keys are too and Tab passes it by', (
      tester,
    ) async {
      final before = FocusNode(), after = FocusNode();
      addTearDown(before.dispose);
      addTearDown(after.dispose);
      await tester.pumpWidget(
        host(
          Column(
            children: [
              Focus(
                focusNode: before,
                child: const SizedBox.square(dimension: 9),
              ),
              StreamlineCalendar(
                firstDate: first,
                lastDate: last,
                currentDate: today,
                selectedDate: today,
                onDateChanged: null,
              ),
              Focus(
                focusNode: after,
                child: const SizedBox.square(dimension: 9),
              ),
            ],
          ),
        ),
      );
      final month = tester.widget<Text>(find.textContaining('2026').first).data;
      for (final key in find.byType(StreamlineIconButton).evaluate()) {
        expect((key.widget as StreamlineIconButton).onPressed, isNull);
      }
      before.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _settled(tester);
      expect(after.hasFocus, isTrue);
      expect(find.text(month!), findsOneWidget);
    });

    testWidgets('months side by side share one pair of keys', (tester) async {
      tester.view
        ..physicalSize = const Size(900, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          StreamlineCalendar.range(
            months: 2,
            firstDate: first,
            lastDate: last,
            currentDate: today,
            onRangeChanged: (_) {},
          ),
        ),
      );
      expect(find.byType(StreamlineIconButton), findsNWidgets(2));
      await tester.tap(find.byType(StreamlineIconButton).last);
      await _settled(tester);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('January 2027'), findsOneWidget);
    });
  });

  group('dial', () {
    Widget dial(
      double value,
      ValueChanged<double>? onChanged, {
      bool rtl = false,
    }) => host(
      StreamlineDialPicker(
        value: value,
        min: 16,
        max: 28,
        step: 0.5,
        autofocus: true,
        onChanged: onChanged,
        semanticLabel: 'Cabin',
      ),
      rtl: rtl,
    );

    testWidgets('a drag and the arrow keys turn it by its step', (
      tester,
    ) async {
      var value = 22.0;
      Widget app() => StatefulBuilder(
        builder: (context, set) => dial(value, (v) => set(() => value = v)),
      );
      await tester.pumpWidget(app());
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await _settled(tester);
      expect(value, 22.5);
      final o = tester.getCenter(find.byType(StreamlineDialPicker));
      final g = await tester.startGesture(o + const Offset(0, -30));
      await g.moveTo(o + const Offset(20, -20));
      await g.moveTo(o + const Offset(30, 0));
      await g.up();
      await _settled(tester);
      // Three o'clock: two thirds of the way up the scale's 270 degrees.
      expect(value, 26);
    });

    testWidgets('right to left, it still turns clockwise', (tester) async {
      var value = 22.0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, set) =>
              dial(value, (v) => set(() => value = v), rtl: true),
        ),
      );
      await _settled(tester);
      final o = tester.getCenter(find.byType(StreamlineDialPicker));
      final g = await tester.startGesture(o + const Offset(0, -30));
      await g.moveTo(o + const Offset(20, -20));
      await g.moveTo(o + const Offset(30, 0));
      await g.up();
      await _settled(tester);
      expect(value, 26);
    });

    testWidgets('off, it takes no input and is a disabled slider', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(dial(22, null));
      await _settled(tester);
      final o = tester.getCenter(find.byType(StreamlineDialPicker));
      await tester.dragFrom(o + const Offset(0, -30), const Offset(40, 30));
      await _settled(tester);
      final node = tester.getSemantics(find.bySemanticsLabel('Cabin').first);
      expect(node.getSemanticsData().value, '22');
      semantics.dispose();
    });
  });

  group('wheel', () {
    testWidgets('the arrow keys and a drag turn the drum', (tester) async {
      var at = [2];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 200,
            child: StatefulBuilder(
              builder: (context, set) => StreamlineWheelPicker(
                autofocus: true,
                semanticLabel: 'Platform',
                columns: [
                  StreamlineWheelColumn(
                    itemCount: 9,
                    itemLabel: (i) => 'No. $i',
                  ),
                ],
                selection: at,
                onChanged: (s) => set(() => at = s),
              ),
            ),
          ),
        ),
      );
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await _settled(tester);
      expect(at, [3]);
      await tester.drag(
        find.byType(StreamlineWheelPicker),
        const Offset(0, -62),
      );
      await _settled(tester);
      expect(at.single, greaterThan(3));
    });
  });

  group('data table', () {
    StreamlineDataTableController<String> model() =>
        StreamlineDataTableController<String>(
          rows: const ['Porto', 'Faro', 'Braga'],
          columns: [
            StreamlineDataColumn(id: 'to', label: 'To', sortKey: (r) => r),
            const StreamlineDataColumn(id: 'note', label: 'Note'),
          ],
        );
    Widget table(
      StreamlineDataTableController<String> c, {
      ValueChanged<String>? onActivate,
      double width = 500,
    }) => host(
      SizedBox(
        width: width,
        child: StreamlineDataTable<String>(
          controller: c,
          onActivate: onActivate,
          cellBuilder: (context, r, column) =>
              Text(column.id == 'to' ? r : 'On time'),
        ),
      ),
    );
    List<String> shown(WidgetTester tester) => [
      for (final e in find.byType(Text).evaluate())
        if ((e.widget as Text).data case final d?)
          if (const ['Porto', 'Faro', 'Braga'].contains(d)) d,
    ];

    testWidgets('a heading sorts; a press chooses a row; Enter opens it', (
      tester,
    ) async {
      final c = model();
      addTearDown(c.dispose);
      final opened = <String>[];
      await tester.pumpWidget(table(c, onActivate: opened.add));
      await _settled(tester);
      await tester.tap(find.text('TO'));
      await _settled(tester);
      expect(shown(tester), ['Braga', 'Faro', 'Porto']);
      await tester.tap(find.text('TO'));
      await _settled(tester);
      expect(shown(tester), ['Porto', 'Faro', 'Braga']);
      await tester.tap(find.text('Faro'));
      await _settled(tester);
      expect(c.isSelected('Faro'), isTrue);
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settled(tester);
      expect(opened, hasLength(1));
    });

    testWidgets('the latch over the rows chooses the page, and says mixed', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final c = model()..toggle('Faro');
      addTearDown(c.dispose);
      await tester.pumpWidget(table(c));
      await _settled(tester);
      final all = find.bySemanticsLabel('Select all');
      expect(
        tester.getSemantics(all).flagsCollection.isChecked,
        CheckedState.mixed,
      );
      await tester.tap(all);
      await _settled(tester);
      expect(c.pageSelection, RawDataTableSelection.all);
      semantics.dispose();
    });

    testWidgets('it scrolls where it is too narrow, and says when empty', (
      tester,
    ) async {
      final c = model();
      addTearDown(c.dispose);
      await tester.pumpWidget(table(c, width: 180));
      await _settled(tester);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      // Where it goes on under the frame, the frame's edge shades it.
      final edge = find
          .ancestor(
            of: find.byType(SingleChildScrollView),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.foregroundPainter != null,
            ),
          )
          .first;
      final s = tester.getSize(edge);
      const deep = 26.0;
      PaintPattern shaded(Rect at) => paints
        ..something((method, args) => method == #drawRect && args.first == at);
      expect(edge, shaded(Rect.fromLTWH(s.width - deep, 0, deep, s.height)));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-2000, 0),
      );
      await _settled(tester);
      expect(edge, shaded(Rect.fromLTWH(0, 0, deep, s.height)));
      await tester.pumpWidget(table(c));
      await _settled(tester);
      expect(find.byType(SingleChildScrollView), findsNothing);
      c.rows = const [];
      await _settled(tester);
      expect(find.text('No results'), findsOneWidget);
    });
  });

  testWidgets('a table too narrow for its columns cuts one at its edge', (
    tester,
  ) async {
    final c = StreamlineDataTableController<int>(
      rows: const [1, 2],
      rowKey: (r) => r,
      columns: [
        for (final id in ['Train', 'To', 'Leaves', 'Fare'])
          StreamlineDataColumn(id: id, label: id, sortKey: (r) => r),
      ],
    );
    addTearDown(c.dispose);
    for (var width = 260.0; width < 440; width += 10) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: width,
            child: StreamlineDataTable<int>(
              controller: c,
              cellBuilder: (_, row, _) => Text('$row'),
            ),
          ),
        ),
      );
      await _settled(tester);
      final window = find.byType(SingleChildScrollView);
      expect(window, findsOneWidget, reason: 'width $width');
      final edge = tester.getRect(window).right;
      // Some column goes on under the frame's edge, clearly begun.
      final starts = [
        for (final label in ['TRAIN', 'TO', 'LEAVES', 'FARE'])
          tester.getRect(find.text(label)).left - 11,
      ];
      final ends = [...starts.skip(1), starts.last + 93];
      final begun = [
        for (final (i, start) in starts.indexed)
          if (start < edge - 24 && ends[i] > edge + 12) i,
      ];
      expect(begun, isNotEmpty, reason: 'width $width');
    }
  });

  group('charts', () {
    StreamlineChartSeries series(String label, List<double?> ys) =>
        StreamlineChartSeries(
          label: label,
          points: [
            for (final (i, y) in ys.indexed)
              StreamlineChartPoint(i.toDouble(), y),
          ],
        );
    const days = ['Mon', 'Tue', 'Wed'];
    Widget line(
      List<StreamlineChartSeries> s, {
      ValueChanged<StreamlineChartPointRef?>? onPick,
    }) => host(
      SizedBox(
        width: 400,
        child: StreamlineLineChart(
          semanticLabel: 'Passengers',
          categories: days,
          series: s,
          onActivePointChanged: onPick,
        ),
      ),
    );

    testWidgets('the pointer picks a point and a tag reads every series', (
      tester,
    ) async {
      StreamlineChartPointRef? at;
      await tester.pumpWidget(
        line([
          series('North', [320, 410, 380]),
          series('South', [280, 300, null]),
        ], onPick: (p) => at = p),
      );
      await _settled(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.byType(RawChart)));
      await _settled(tester);
      expect(at?.index, 1);
      expect(find.text('Tue'), findsOneWidget);
      expect(find.text('410'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await _settled(tester);
      expect(at, isNull);
      expect(find.text('410'), findsNothing);
    });

    testWidgets('the tag stays on the chart', (tester) async {
      await tester.pumpWidget(
        line([
          series('North', [320, 410, 380]),
          series('South', [280, 300, 350]),
        ]),
      );
      await _settled(tester);
      final box = tester.getRect(find.byType(RawChart));
      final mouse = await _mouse(tester);
      for (final t in [0.2, 0.5, 0.95]) {
        final at = Offset(box.left + box.width * t, box.center.dy);
        await mouse.moveTo(at);
        await _settled(tester);
        final tag = tester.getRect(
          find.ancestor(
            of: find.text('North').first,
            matching: find.byType(IntrinsicWidth),
          ),
        );
        expect(box.contains(tag.centerLeft), isTrue);
        expect(box.contains(tag.centerRight), isTrue);
      }
    });

    testWidgets('the tag hides neither its own bar nor the scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 470,
            child: StreamlineBarChart(
              semanticLabel: 'Trains',
              categories: const ['A', 'B', 'C', 'D', 'E', 'F', 'G'],
              series: [
                series('Economy', [320, 410, 380, 440, 520, 290, 210]),
                series('First', [80, 120, 95, 130, 180, 60, 40]),
              ],
            ),
          ),
        ),
      );
      final chart = tester.getRect(find.byType(StreamlineBarChart));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (var i = 0; i < 7; i++) {
        final at = Offset(
          chart.left + 62 + (i + 0.5) * (chart.width - 80) / 7,
          chart.top + 150,
        );
        await mouse.moveTo(at);
        await _settled(tester);
        final title = find.text('ABCDEFG'[i]);
        expect(title, findsOneWidget);
        final tag = tester.getRect(
          find.ancestor(of: title, matching: find.byType(IntrinsicWidth)),
        );
        expect(tag.left, greaterThan(chart.left + 40), reason: 'category $i');
        expect(tag.right, lessThanOrEqualTo(chart.right));
        expect(tag.top, greaterThanOrEqualTo(chart.top));
        // Over its bars it stays above them; otherwise it is beside them.
        if (tag.left < at.dx && tag.right > at.dx) {
          expect(tag.bottom, lessThan(chart.top + 110), reason: 'category $i');
        }
      }
    });

    testWidgets('at rest its window is plain: no reflection shows', (
      tester,
    ) async {
      final shot = GlobalKey();
      await tester.pumpWidget(
        host(
          RepaintBoundary(
            key: shot,
            child: SizedBox(
              width: 400,
              child: StreamlineLineChart(
                semanticLabel: 'Passengers',
                categories: days,
                series: [
                  series('North', [1, 2, 3]),
                ],
              ),
            ),
          ),
        ),
      );
      await _settled(tester);
      await tester.runAsync(() async {
        final image =
            await (shot.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = (await image.toByteData())!;
        // Above the plot, across the middle.
        int at(int x) => bytes.getUint32((13 * image.width + x) * 4);
        for (var x = 170; x < 230; x++) {
          expect(at(x), at(150), reason: 'x $x');
        }
        image.dispose();
      });
    });

    testWidgets('an empty chart says so', (tester) async {
      await tester.pumpWidget(
        line([
          series('North', [null, null, null]),
        ]),
      );
      await _settled(tester);
      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('the arrow keys pick bars', (tester) async {
      final picks = <int?>[];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: StreamlineBarChart(
              semanticLabel: 'On time',
              categories: days,
              highlightedIndex: 2,
              series: [
                series('On time', [42, 0, 45]),
              ],
              onActivePointChanged: (p) => picks.add(p?.index),
            ),
          ),
        ),
      );
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settled(tester);
      expect(picks.whereType<int>(), isNotEmpty);
      expect(find.text('On time'), findsOneWidget);
    });

    test("the card's printed words read, lit for the focus too", () {
      for (final theme in [
        StreamlineThemeData.day(),
        StreamlineThemeData.night(),
      ]) {
        final c = theme.colors;
        expect(_ratio(c.inkSoft, c.dial), greaterThanOrEqualTo(4.5));
      }
    });

    test('series are told apart by hue, none of them the accent', () {
      for (final c in [
        StreamlineThemeData.day().colors,
        StreamlineThemeData.night().colors,
      ]) {
        final hues = [
          for (var i = 0; i < 5; i++)
            HSLColor.fromColor(streamlineSeriesColor(c, i)).hue,
          HSLColor.fromColor(c.accent).hue,
        ];
        for (var i = 0; i < hues.length; i++) {
          for (var j = i + 1; j < hues.length; j++) {
            final d = (hues[i] - hues[j]).abs();
            expect(
              math.min(d, 360 - d),
              greaterThan(12),
              reason: '$i and $j: $hues',
            );
          }
        }
      }
    });
  });

  // A mark that stands for a chart's series (a project's square in a list)
  // takes the series' ink: never the accent, each its own, and a mark's 3 to
  // 1 on the card it sits on.
  for (final night in [false, true]) {
    testWidgets('series ink on a card (${night ? 'night' : 'day'})', (
      tester,
    ) async {
      late List<Color> inks;
      late StreamlineColors colors;
      await tester.pumpWidget(
        host(
          night: night,
          StreamlineCard(
            child: Builder(
              builder: (context) {
                colors = StreamlineTheme.of(context).colors;
                inks = [
                  for (var i = 0; i < 5; i++) streamlineSeriesInk(context, i),
                ];
                return const SizedBox.square(dimension: 10);
              },
            ),
          ),
        ),
      );
      double ratio(Color a, Color b) {
        final (x, y) = (a.computeLuminance(), b.computeLuminance());
        return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
      }

      expect(inks.toSet(), hasLength(5));
      for (final ink in inks) {
        expect(ink, isNot(colors.accent));
        expect(ratio(ink, colors.enamel), greaterThanOrEqualTo(3));
      }
    });
  }

  // A bar chart's names, read from its painted ink: each one isolated as the
  // difference between the chart with that name alone and with none, each
  // bar as the difference its highlight makes. Seven days at the widths the
  // chart takes on Stint's Today at 390 (358) and 1440 (552).
  group('bar chart names', () {
    const hours = [2.5, 4.0, 1.5, 6.0, 3.5, 5.0, 2.0];
    const english = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const arabic = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    const today = 4;

    Future<(ByteData, int)> shot(
      WidgetTester tester, {
      required double width,
      required bool rtl,
      required List<String> names,
      int? highlighted,
    }) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        host(
          rtl: rtl,
          RepaintBoundary(
            key: key,
            child: SizedBox(
              width: width,
              child: StreamlineBarChart(
                semanticLabel: 'Hours',
                categories: names,
                highlightedIndex: highlighted,
                height: 124,
                series: [
                  StreamlineChartSeries(
                    label: 'Hours',
                    points: [
                      for (final (i, h) in hours.indexed)
                        StreamlineChartPoint(i.toDouble(), h),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = (await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData();
        image.dispose();
        return data!;
      }))!;
      return (bytes, boundary.size.width.round() * 2);
    }

    // Where two shots differ, read as the Today checks' paint probe reads
    // ink: shot at 2x, a pixel counting from half the greatest difference;
    // the bounds in logical pixels, and how many pixels.
    (Rect?, int) ink((ByteData, int) a, (ByteData, int) b) {
      final (x, width) = a;
      final (y, _) = b;
      int differs(int i) {
        var most = 0;
        for (var k = 0; k < 4; k++) {
          most = math.max(most, (x.getUint8(i + k) - y.getUint8(i + k)).abs());
        }
        return most;
      }

      var peak = 0;
      for (var i = 0; i < x.lengthInBytes; i += 4) {
        peak = math.max(peak, differs(i));
      }
      if (peak < 16) return (null, 0);
      final threshold = (peak + 1) ~/ 2;
      var count = 0;
      int? left, top, right, bottom;
      for (var i = 0; i < x.lengthInBytes; i += 4) {
        if (differs(i) < threshold) continue;
        count++;
        final px = (i ~/ 4) % width, py = (i ~/ 4) ~/ width;
        left = math.min(left ?? px, px);
        right = math.max(right ?? px, px);
        top = math.min(top ?? py, py);
        bottom = math.max(bottom ?? py, py);
      }
      return (
        Rect.fromLTRB(left! / 2, top! / 2, (right! + 1) / 2, (bottom! + 1) / 2),
        count,
      );
    }

    for (final width in [358.0, 552.0]) {
      for (final rtl in [false, true]) {
        for (final (language, names) in [
          ('English', english),
          ('Arabic', arabic),
        ]) {
          testWidgets('at $width ${rtl ? 'right to left' : 'left to right'} in '
              '$language: each name under its bar, today bold', (tester) async {
            Future<(ByteData, int)> take(List<String> n, [int? h]) =>
                shot(tester, width: width, rtl: rtl, names: n, highlighted: h);
            List<String> only(int i) => [
              for (final (j, n) in names.indexed) j == i ? n : '',
            ];
            final none = List.filled(7, '');
            final blank = await take(none);
            final blankToday = await take(none, today);
            final all = await take(names);
            final bars = <Rect>[];
            var printed = 0;
            for (var i = 0; i < 7; i++) {
              // The bar: what marking it changes, above the names.
              final bar = ink(await take(none, i), blank).$1!;
              final (label, plain) = ink(await take(only(i)), blank);
              expect(label, isNotNull, reason: '${names[i]} is printed');
              bars.add(bar);
              printed += plain;
              expect(
                label!.center.dx,
                closeTo(bar.center.dx, 1),
                reason: '${names[i]} centred under its bar',
              );
              expect(
                label.top,
                greaterThan(bar.bottom),
                reason: '${names[i]} below the base line',
              );
              // Today's name, and only today's, is the bold one.
              final (_, marked) = ink(await take(only(i), today), blankToday);
              if (i == today) {
                expect(marked, greaterThan(plain), reason: 'today bold');
              } else {
                expect(marked, plain, reason: '${names[i]} not bold');
              }
            }
            for (var i = 1; i < 7; i++) {
              expect(
                rtl
                    ? bars[i].center.dx < bars[i - 1].center.dx
                    : bars[i].center.dx > bars[i - 1].center.dx,
                isTrue,
                reason:
                    'the days run ${rtl ? 'right to left' : 'left to right'}',
              );
            }
            // The shot of them all holds every name's ink: none is dropped.
            expect(ink(all, blank).$2, printed, reason: 'every name printed');
          });
        }
      }
    }
  });
}
