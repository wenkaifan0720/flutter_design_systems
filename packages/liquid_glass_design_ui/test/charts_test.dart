import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _steps = <double>[5200, 8400, 6100, 9800, 7300, 11200, 4300];
const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

bool _isBlue(List<int> c) => c[2] > 200 && c[0] < 90;

// The middles of the runs of blue along row [y]: the bars there.
List<double> _bars(Seen s, double y) {
  final out = <double>[];
  double? from;
  for (var x = 0; x <= s.width; x++) {
    final blue = x < s.width && _isBlue(s.colour(Offset(x + .5, y)));
    if (blue && from == null) from = x.toDouble();
    if (!blue && from != null) {
      out.add((from + x) / 2);
      from = null;
    }
  }
  return out;
}

// The rows down column [x] darker than the page by more than [by]: the grid's lines there.
List<int> _lines(Seen s, double x, double top, double bottom, {int by = 20}) {
  final rows = <int>[];
  for (var y = top.floor(); y < bottom; y++) {
    if (s.at(Offset(x, y + .5)) < 255 - by &&
        (rows.isEmpty || rows.last < y - 1)) {
      rows.add(y);
    }
  }
  return rows;
}

void main() {
  SceneBinding.instance;
  int? picked;
  setUp(() => picked = null);

  Widget week({bool enabled = true, List<double> values = _steps}) => SizedBox(
    width: 400,
    height: 260,
    child: GlassBarChart(
      semanticLabel: 'Steps this week',
      categories: _days,
      series: [GlassChartSeries(label: 'Steps', values: values)],
      enabled: enabled,
      onSelected: (i) => picked = i,
    ),
  );

  testWidgets(
    "the value axis has Apple's ticks: 0 to 15,000 by 5,000 for a week up to 11,200",
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(week(), color: _white));
      await t.pumpAndSettle();
      final seen = await see(t), bars = _bars(seen, 340);
      expect(bars, hasLength(7));
      // Between the first two bars only the values' lines cross.
      // A line on a whole point shares itself between two rows of pixels: each is only a little darker.
      final rows = _lines(seen, (bars[0] + bars[1]) / 2 + 3, 100, 365, by: 6);
      expect(rows, hasLength(4), reason: '0, 5,000, 10,000 and 15,000: $rows');
      expect(
        rows.first,
        inInclusiveRange(109, 110),
        reason: "the top line at the chart's top",
      );
      expect(
        (rows[3] - rows[2]).toDouble(),
        closeTo((rows[1] - rows[0]).toDouble(), 1),
      );
    },
  );

  testWidgets(
    'nothing but zeros counts up from zero, which stands at the foot; only a line that need not show zero runs to both sides of it',
    (t) async {
      const zeros = <double>[0, 0, 0, 0, 0, 0, 0];
      final asked = <double>{};
      final hours = RawChartValueFormat.custom((v, figure, _) {
        asked.add(v);
        return '${figure}h';
      });

      const series = [GlassChartSeries(label: 'Hours', values: zeros)];
      Future<List<int>> lines(Widget chart) async {
        // Each on a page of its own: a chart in the place of another runs from its scale to the new one.
        await t.pumpWidget(const SizedBox());
        asked.clear();
        await t.pumpWidget(
          stage(SizedBox(width: 400, height: 260, child: chart), color: _white),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        // Between the first two bars, where there are any, only the values' lines cross.
        final seen = await see(t), bars = _bars(seen, 340);
        return _lines(
          seen,
          bars.isEmpty ? 240 : (bars[0] + bars[1]) / 2 + 3,
          100,
          365,
          by: 6,
        );
      }

      await ready(t);
      final week = await lines(
        const GlassBarChart(
          semanticLabel: 'Hours this week',
          categories: _days,
          series: [GlassChartSeries(label: 'Hours', values: _steps)],
        ),
      );
      for (final chart in [
        GlassBarChart(
          semanticLabel: 'Hours this week',
          categories: _days,
          series: series,
          valueFormat: hours,
        ),
        GlassLineChart(
          semanticLabel: 'Hours this week',
          categories: _days,
          series: series,
          valueFormat: hours,
        ),
      ]) {
        final rows = await lines(chart);
        expect(asked, {0, 1, 2, 3, 4}, reason: '$chart');
        expect(rows, hasLength(5), reason: '$rows');
        expect(
          rows.last,
          closeTo(week.last, 1),
          reason: 'zero stands where it does under a week with hours: $rows',
        );
      }
      await lines(
        GlassLineChart(
          semanticLabel: 'Hours this week',
          categories: _days,
          series: series,
          valueFormat: hours,
          includesZero: false,
        ),
      );
      expect(asked, containsAll(<double>[-1, 0, 1]));
    },
  );

  testWidgets(
    'a quick tap picks nothing; a finger held a moment picks, moves the pick and lets go as it lifts',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(week(), color: _white));
      await t.pumpAndSettle();
      final bars = _bars(await see(t), 340);
      await t.tapAt(Offset(bars[2], 300));
      await t.pumpAndSettle();
      expect(picked, isNull, reason: "Apple's picks nothing on a tap");
      expect(find.byType(GlassChartCallout), findsNothing);
      final g = await t.startGesture(Offset(bars[2], 300));
      await t.pump(const Duration(milliseconds: 60));
      expect(picked, isNull, reason: 'not yet');
      await t.pump(const Duration(milliseconds: 80));
      expect(picked, 2);
      expect(find.text('Wed'), findsOneWidget);
      expect(find.text('6,100'), findsOneWidget);
      final callout = t.getRect(find.byType(GlassChartCallout));
      expect(
        callout.bottom,
        closeTo(100, .5),
        reason: 'its foot 10 points over the plot',
      );
      expect(callout.center.dx, closeTo(bars[2], 1));
      await g.moveTo(Offset(bars[5], 300));
      await t.pump();
      expect(picked, 5);
      expect(find.text('11,200'), findsOneWidget);
      await g.up();
      await t.pump();
      expect(picked, isNull);
      expect(find.byType(GlassChartCallout), findsNothing);
    },
  );

  Future<void> hold(WidgetTester t, Offset at) async {
    final g = await t.startGesture(at);
    await t.pump(const Duration(milliseconds: 150));
    addTearDown(g.up);
  }

  testWidgets("a callout at the edge stays within the chart's width", (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(week(), color: _white));
    await t.pumpAndSettle();
    await hold(t, Offset(_bars(await see(t), 340)[0], 300));
    expect(
      t.getRect(find.byType(GlassChartCallout)).left,
      greaterThanOrEqualTo(20),
    );
  });

  testWidgets(
    'a finger dragged along scrubs through the bars and lifting lets go',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(week(), color: _white));
      await t.pumpAndSettle();
      final bars = _bars(await see(t), 340), seen = <int>[];
      final g = await t.startGesture(Offset(bars[0], 300));
      for (var i = 1; i <= 30; i++) {
        await g.moveTo(Offset(bars[0] + (bars[4] - bars[0]) * i / 30, 300));
        await t.pump(const Duration(milliseconds: 16));
        if (picked != null && (seen.isEmpty || seen.last != picked)) {
          seen.add(picked!);
        }
      }
      expect(seen, [0, 1, 2, 3, 4]);
      await g.up();
      await t.pumpAndSettle();
      expect(picked, isNull);
      expect(find.byType(GlassChartCallout), findsNothing);
    },
  );

  testWidgets('the keyboard steps through the bars', (t) async {
    await ready(t);
    await t.pumpWidget(stage(week(), color: _white));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    final first = picked;
    expect(first, isNotNull);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(picked, first! + 1);
    await t.sendKeyEvent(LogicalKeyboardKey.end);
    await t.pumpAndSettle();
    expect(picked, 6);
  });

  for (final platform in [
    TargetPlatform.iOS,
    TargetPlatform.android,
    TargetPlatform.macOS,
  ]) {
    testWidgets(
      'it shows that the keyboard is on it before an arrow picks a value, and nothing for a finger, on ${platform.name}',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          stage(
            RawPlatformScope(platform: platform, child: week()),
            color: _white,
          ),
        );
        await t.pumpAndSettle();
        final chart = t.getRect(find.byType(GlassBarChart)),
            rest = await see(t);
        final finger = await t.startGesture(chart.center);
        await finger.moveBy(const Offset(40, 0));
        await finger.up();
        await t.pumpAndSettle();
        expect((await see(t)).changed(rest, by: 2), Rect.zero);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(picked, isNull);
        final shown = await see(t), ring = shown.changed(rest, by: 2);
        expect(ring.width, greaterThan(chart.width));
        expect(ring.height, greaterThan(chart.height));
        // It leaves the numbers and the names at the chart's edges alone.
        for (var x = chart.left + 2; x < chart.right - 2; x += 3) {
          final at = Offset(x, chart.bottom - 2);
          expect(shown.colour(at), rest.colour(at), reason: '$at');
        }
        // The top number stands half over the chart's edge.
        for (var y = chart.top - 4; y < chart.bottom; y++) {
          for (var x = chart.right - 12; x < chart.right; x += 2) {
            final at = Offset(x, y);
            expect(shown.colour(at), rest.colour(at), reason: '$at');
          }
        }
      },
    );
  }

  testWidgets("a screen reader hears the chart's name and its values", (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await ready(t);
    await t.pumpWidget(stage(week()));
    await t.pumpAndSettle();
    final node = find.bySemanticsLabel(RegExp('Steps this week'));
    expect(node, findsOneWidget);
    final data = t.getSemantics(node).getSemanticsData();
    expect(
      '${data.label} ${data.value}',
      contains('11,200'),
      reason: 'the highest value in its sentence',
    );
    heard.dispose();
  });

  testWidgets(
    "names too wide for their bars are cut as Apple's are, never dropped: first letters and an ellipsis, then the ellipsis alone",
    (t) async {
      // Apple's at AX2 (376 points wide): 'M… Tue W… T… Fri Sat Sun'; 290 wide: '… T… … … Fri … …'. Swift Charts keeps
      // every name and shortens it; it neither drops nor wraps them. The test font draws each letter as a box one em wide.
      Future<List<double>> names(double text) async {
        await t.pumpWidget(stage(week(), color: _white, text: text));
        await t.pumpAndSettle();
        final seen = await see(t);
        // The names' lowest row of ink: under the value axis's '0'.
        var best = <double>[];
        for (var y = 379; y >= 330 && best.isEmpty; y--) {
          final runs = <double>[];
          int? from;
          for (var x = 0; x <= 330; x++) {
            final c = x < 330
                ? seen.colour(Offset(x + .5, y + .5))
                : const [255, 255, 255];
            final ink = c[0] < 200 && !_isBlue(c);
            if (ink && from == null) from = x;
            if (!ink && from != null) {
              runs.add((x - from).toDouble());
              from = null;
            }
          }
          best = runs;
        }
        return best;
      }

      await ready(t);
      // xxxLarge: 'Mon' is too wide; 'M…' fits.
      final cut = await names(23 / 17);
      expect(cut, hasLength(7), reason: 'every day keeps a name: $cut');
      // At 200 %: not even one letter and the ellipsis fit, so the ellipsis alone, half as wide.
      final dots = await names(2);
      expect(dots, hasLength(7), reason: 'every day keeps a name: $dots');
      // The names are 17.2 points at xxxLarge and 25 at 200 %, as Apple's 17.2 and 24.2 at AX2.
      for (var i = 0; i < 7; i++) {
        expect(
          cut[i],
          closeTo(2 * 17.2, 2),
          reason: "a letter and the ellipsis: $cut",
        );
        expect(dots[i], closeTo(25, 2), reason: 'the ellipsis alone: $dots');
      }
    },
  );

  testWidgets("a chart that can't be used looks the same and picks nothing", (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(week(), color: _white));
    await t.pumpAndSettle();
    final on = await see(t);
    await t.pumpWidget(stage(week(enabled: false), color: _white));
    await t.pumpAndSettle();
    final off = await see(t);
    expect(off.changed(on, by: 2), Rect.zero);
    await hold(t, Offset(_bars(off, 340)[2], 300));
    expect(picked, isNull);
  });

  testWidgets("no values draw nothing, as Apple's chart with no data", (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      stage(const SizedBox(width: 400, height: 260), color: _white),
    );
    final page = await see(t);
    await t.pumpWidget(
      stage(
        const SizedBox(
          width: 400,
          height: 260,
          child: GlassBarChart(
            semanticLabel: 'Steps',
            categories: [],
            series: [GlassChartSeries(label: 'Steps', values: [])],
          ),
        ),
        color: _white,
      ),
    );
    await t.pumpAndSettle();
    expect((await see(t)).changed(page, by: 2), Rect.zero);
  });

  testWidgets(
    "right to left: the values' labels go to the left and Monday to the right",
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(week(), color: _white));
      await t.pumpAndSettle();
      final ltr = _bars(await see(t), 340);
      await t.pumpWidget(stage(week(), color: _white, way: TextDirection.rtl));
      await t.pumpAndSettle();
      final rtl = _bars(await see(t), 340);
      expect(
        rtl.first,
        greaterThan(ltr.first + 40),
        reason: 'the plot starts past the labels on the left',
      );
      expect(rtl.last, closeTo(440 - ltr.first, 2), reason: 'Monday mirrored');
    },
  );

  testWidgets("larger text: the labels' row grows and the bars' foot rises", (
    t,
  ) async {
    await ready(t);
    int foot(Seen s, double x) {
      var y = 369;
      while (y > 110 && !_isBlue(s.colour(Offset(x, y + .5)))) {
        y--;
      }
      return y;
    }

    await t.pumpWidget(stage(week(), color: _white));
    await t.pumpAndSettle();
    final small = await see(t);
    await t.pumpWidget(stage(week(), color: _white, text: 33 / 17));
    await t.pumpAndSettle();
    final big = await see(t);
    expect(
      foot(big, _bars(big, 300)[5]),
      lessThan(foot(small, _bars(small, 300)[5]) - 10),
    );
  });

  testWidgets(
    "a label along numbers keeps its place and is cut short of the next one's line",
    (t) async {
      await ready(t);
      // The labels along the foot, solid in the test's font: where each starts and ends.
      Future<List<(int, int)>> labels(int letters, TextDirection way) async {
        await t.pumpWidget(_along('H' * letters, way));
        await t.pumpAndSettle();
        final seen = await see(t), out = <(int, int)>[];
        int? from;
        for (var x = 0; x <= seen.width; x++) {
          final ink =
              x < seen.width &&
              [for (var y = 352; y < 370; y++) seen.at(Offset(x + .5, y + .5))]
                  .any((c) => c < 170);
          if (ink) from ??= x;
          if (!ink && from != null) {
            // The font's letters can leave a hair between them.
            if (out.isNotEmpty && from - out.last.$2 < 3) {
              out.last = (out.last.$1, x);
            } else {
              out.add((from, x));
            }
            from = null;
          }
        }
        // Right to left the values' 0 stands before them, one letter alone.
        return out.where((l) => l.$2 - l.$1 > 12).toList();
      }

      for (final way in TextDirection.values) {
        final rtl = way == TextDirection.rtl;
        final whole = await labels(6, way), cut = await labels(12, way);
        expect(whole, hasLength(greaterThan(2)), reason: '$way');
        for (final (i, (a, b)) in whole.indexed) {
          // The last one has less room, up to the plot's end.
          if (i == (rtl ? 0 : whole.length - 1)) continue;
          expect(b - a, closeTo(66, 2), reason: '$way, $i of $whole');
        }
        expect(cut, hasLength(whole.length), reason: '$way');
        for (final (i, (a, b)) in cut.indexed) {
          final (from, to) = whole[i];
          expect(rtl ? b : a, closeTo(rtl ? to : from, 1), reason: '$way, $i');
          if (i > 0) {
            expect(a - cut[i - 1].$2, greaterThanOrEqualTo(4), reason: '$way');
          }
        }
      }
    },
  );

  testWidgets("a cut label's dots are where the page reads to", (t) async {
    await ready(t);
    for (final way in TextDirection.values) {
      // The test's font draws a p under the line only, and the dots over it too.
      await t.pumpWidget(_along('p' * 12, way));
      await t.pumpAndSettle();
      final seen = await see(t);
      bool ink(int x, int from, int to) =>
          [for (var y = from; y < to; y++) seen.at(Offset(x + .5, y + .5))]
              .any((c) => c < 170);
      final low = [
            for (var x = 0; x < seen.width; x++)
              if (ink(x, 352, 370)) x,
          ],
          high = [
            for (var x = 0; x < seen.width; x++)
              if (ink(x, 352, 361)) x,
          ];
      expect(high, isNotEmpty, reason: '$way');
      // The first label from the page's start: its dots are away from there.
      final rtl = way == TextDirection.rtl;
      final start = rtl ? low.last : low.first;
      final dots = rtl
          ? high.lastWhere((x) => x < start - 12)
          : high.firstWhere((x) => x > start + 12);
      expect((dots - start).abs(), inInclusiveRange(66, 132), reason: '$way');
    }
  });

  testWidgets(
    "in the dark: the dark system blue, and the values' lines a white at 30 % across the black",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(week(), color: _black, brightness: Brightness.dark),
      );
      await t.pumpAndSettle();
      final seen = await see(t), bars = _bars(seen, 340);
      expect(bars, hasLength(7));
      final c = seen.colour(Offset(bars[5], 300));
      expect(
        (c[0] - 0).abs() <= 4 &&
            (c[1] - 145).abs() <= 4 &&
            (c[2] - 255).abs() <= 4,
        isTrue,
        reason: 'the dark system blue: $c',
      );
      // Between the first two bars the values' lines: rows lighter than the black, each a share of #EBEBF5 at 30 %, 71.
      final x = (bars[0] + bars[1]) / 2 + 3, rows = <int>[];
      for (var y = 100; y < 365; y++) {
        if (seen.at(Offset(x, y + .5)) > 6 &&
            (rows.isEmpty || rows.last < y - 1)) {
          rows.add(y);
        }
      }
      expect(rows, hasLength(4), reason: '0, 5,000, 10,000 and 15,000: $rows');
      var most = 0.0;
      for (var y = rows.first - 1; y <= rows.first + 2; y++) {
        most = math.max(most, seen.at(Offset(x, y + .5)));
      }
      // A hairline across two rows of pixels: a share of the 71, far under the ink's white.
      expect(most, inInclusiveRange(10, 40), reason: 'a line, not the ink');
    },
  );

  testWidgets(
    'new values spring to their place; with Reduce Motion they are there at once',
    (t) async {
      await ready(t);
      Widget chart(List<double> v, bool calm) => Builder(
        builder: (context) => RawMotionScope(
          mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(),
            child: week(values: v),
          ),
        ),
      );
      for (final calm in [false, true]) {
        await t.pumpWidget(stage(chart(_steps, calm), color: _white));
        await t.pumpAndSettle();
        final before = await see(t), x = _bars(before, 340)[0];
        int top(Seen s) {
          var y = 111;
          while (y < 369 && !_isBlue(s.colour(Offset(x, y + .5)))) {
            y++;
          }
          return y;
        }

        final from = top(before);
        await t.pumpWidget(
          stage(chart([10000, ..._steps.skip(1)], calm), color: _white),
        );
        await t.pump(const Duration(milliseconds: 34));
        final during = top(await see(t));
        await t.pumpAndSettle();
        final to = top(await see(t));
        expect(to, lessThan(from - 50));
        if (calm) {
          expect(during, closeTo(to, 1), reason: 'at once');
        } else {
          expect(
            during,
            inExclusiveRange(to + 2, from - 2),
            reason: 'on its way',
          );
        }
      }
    },
  );

  testWidgets(
    'more series stack, with a legend of their colours under the chart',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          const SizedBox(
            width: 400,
            height: 300,
            child: GlassBarChart(
              semanticLabel: 'Cups',
              categories: ['Jan', 'Feb'],
              series: [
                GlassChartSeries(label: 'Coffee', values: [42, 38]),
                GlassChartSeries(label: 'Tea', values: [20, 24]),
              ],
            ),
          ),
          color: _white,
        ),
      );
      await t.pumpAndSettle();
      bool green(List<int> c) => c[1] > 180 && c[0] < 90 && c[2] < 120;
      final seen = await see(t), x = _bars(seen, 300).first;
      var tea = 0, coffee = 0;
      for (var y = 90; y < 390; y++) {
        final c = seen.colour(Offset(x, y + .5));
        if (green(c)) tea++;
        if (_isBlue(c)) coffee++;
      }
      expect(tea, greaterThan(20), reason: 'tea on top of coffee');
      expect(coffee, greaterThan(tea), reason: 'coffee, the larger, below');
      var legend = false;
      for (var y = 360; y < 390; y++) {
        for (var xx = 20; xx < 140; xx++) {
          if (green(seen.colour(Offset(xx + .5, y + .5)))) legend = true;
        }
      }
      expect(legend, isTrue, reason: "tea's dot in the legend");
    },
  );

  testWidgets('over stacked bars a pointer reads the segment under it', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        const SizedBox(
          width: 400,
          height: 300,
          child: GlassBarChart(
            semanticLabel: 'Steps',
            categories: ['Sat', 'Sun'],
            series: [
              GlassChartSeries(label: 'Walking', values: [4300, 4300]),
              GlassChartSeries(label: 'Running', values: [1500, 1500]),
            ],
          ),
        ),
        color: _white,
      ),
    );
    await t.pumpAndSettle();
    bool green(List<int> c) => c[1] > 180 && c[0] < 90 && c[2] < 120;
    final seen = await see(t), x = _bars(seen, 300).first;
    final walking = <double>[], running = <double>[];
    for (var y = 0; y < 480; y++) {
      final c = seen.colour(Offset(x, y + .5));
      if (_isBlue(c)) walking.add(y + .5);
      if (green(c)) running.add(y + .5);
    }
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    for (final (ys, name) in [
      (walking, 'Walking'),
      (running, 'Running'),
      (walking, 'Walking'),
    ]) {
      await mouse.moveTo(Offset(x, (ys.first + ys.last) / 2));
      await t.pumpAndSettle();
      expect(
        find.textContaining(name),
        findsOneWidget,
        reason: 'over the $name segment',
      );
    }
  });

  testWidgets(
    "where the bars scroll, a pick's callout rises over the chart and stays within the part in view",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 400,
            height: 260,
            child: GlassBarChart(
              semanticLabel: 'Minutes',
              categories: [for (var d = 1; d <= 30; d++) '$d'],
              series: [
                GlassChartSeries(
                  label: 'Minutes',
                  values: [for (var d = 1; d <= 30; d++) 10.0 + d],
                ),
              ],
              visibleCount: 7,
              initialCategory: 23,
            ),
          ),
          color: _white,
        ),
      );
      await t.pumpAndSettle();
      final chart = t.getRect(find.byType(GlassBarChart));
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (final at in [
        chart.center,
        Offset(chart.left + 4, chart.center.dy),
      ]) {
        await mouse.moveTo(at);
        await t.pumpAndSettle();
        final callout = t.getRect(find.byType(GlassChartCallout));
        expect(
          callout.bottom,
          lessThanOrEqualTo(chart.top),
          reason: 'over the chart',
        );
        expect(
          callout.left,
          greaterThanOrEqualTo(chart.left - .5),
          reason: 'within the part in view',
        );
        final seen = await see(t);
        expect(
          seen.at(callout.center),
          lessThan(250),
          reason: 'and seen there, not cut away',
        );
      }
    },
  );

  testWidgets(
    'a line: a finger held picks the nearest value and a callout says it',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 400,
            height: 240,
            child: GlassLineChart(
              semanticLabel: 'Sales',
              categories: const ['Jan', 'Feb', 'Mar', 'Apr'],
              series: const [
                GlassChartSeries(
                  label: 'Sales',
                  values: [820, 940, 1240, 1100],
                ),
              ],
              onSelected: (i) => picked = i,
            ),
          ),
          color: _white,
        ),
      );
      await t.pumpAndSettle();
      await hold(t, const Offset(200, 250));
      expect(picked, 2);
      expect(find.text('Mar'), findsOneWidget);
      expect(find.text('1,240'), findsOneWidget);
    },
  );

  testWidgets(
    "a number's label under the axis stays within the plot: one that would pass its end is cut short of it",
    (t) async {
      await ready(t);
      for (final way in TextDirection.values) {
        var whole = 0, cut = 0;
        // Ticks at 0, 1 and 2, the plot's end at 3: from narrow to wide, 2's label would pass the end at first and then fits.
        for (var width = 200.0; width <= 400; width += 20) {
          Widget chart(String Function(double) name) => stage(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                height: 240,
                child: GlassLineChart(
                  semanticLabel: 'Weeks',
                  formatX: name,
                  series: const [
                    GlassChartSeries(
                      label: 'Hours',
                      x: [0, 1, 2, 3],
                      values: [0, 0, 0, 0],
                    ),
                  ],
                ),
              ),
            ),
            color: _white,
            way: way,
          );
          await t.pumpWidget(chart((x) => ''));
          await t.pumpAndSettle();
          final bare = await see(t);
          Future<Rect> inkOf(int tick) async {
            await t.pumpWidget(chart((x) => x == tick ? 'Week $tick' : ''));
            await t.pumpAndSettle();
            return (await see(t)).changed(bare);
          }

          final one = await inkOf(1), two = await inkOf(2);
          expect(await inkOf(3), Rect.zero, reason: '3 at $width');
          // Six letters of 11 points; cut, the most of them that fit with "…".
          if (two.width < 60) {
            cut++;
            expect(whole, 0, reason: 'cut at $width, not when narrower');
            expect(two.width, greaterThan(30), reason: '2 at $width');
          } else {
            whole++;
          }
          expect(one.width, closeTo(two.width, 1), reason: 'at $width');
          // The end is as far past 2's line as 2's is past 1's.
          final step = (two.left - one.left).abs();
          expect(
            two.width + 1,
            lessThanOrEqualTo(step),
            reason: '$way at $width: $two passes the end',
          );
        }
        expect(whole, greaterThan(0));
        expect(cut, greaterThan(0));
      }
    },
  );

  Widget sales() => SizedBox(
    width: 400,
    height: 240,
    child: GlassLineChart(
      semanticLabel: 'Sales',
      categories: const ['Jan', 'Feb', 'Mar', 'Apr'],
      series: const [
        GlassChartSeries(label: 'Sales', values: [820, 940, 1240, 1100]),
      ],
      onSelected: (i) => picked = i,
    ),
  );

  testWidgets(
    "at 200 % a callout's words grow with the text; it keeps 10 over the plot and within the chart's width",
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(sales(), color: _white, text: 2));
      await t.pumpAndSettle();
      await hold(t, const Offset(200, 250));
      final callout = t.getRect(find.byType(GlassChartCallout)),
          chart = t.getRect(find.byType(GlassLineChart));
      for (final (words, size) in [('Mar', 24.0), ('1,240', 40.0)]) {
        final p = t.renderObject<RenderParagraph>(find.text(words));
        expect(
          p.textScaler.scale(p.text.style!.fontSize!),
          size,
          reason: words,
        );
        expect(p.didExceedMaxLines, isFalse, reason: words);
      }
      expect(callout.bottom, closeTo(110, .5));
      expect(callout.left, greaterThanOrEqualTo(chart.left));
      expect(callout.right, lessThanOrEqualTo(chart.right));
    },
  );

  testWidgets(
    "on a desktop a callout has a Mac's words, 11 over 15, in every kind of chart",
    (t) async {
      const one = [
        GlassChartSeries(label: 'Sales', values: [820, 940, 1240, 1100]),
      ];
      const months = ['Jan', 'Feb', 'Mar', 'Apr'];
      for (final (chart, what) in <(Widget, Type)>[
        (
          const GlassBarChart(
            semanticLabel: 'Sales',
            categories: months,
            series: one,
          ),
          GlassBarChart,
        ),
        (
          const GlassLineChart(
            semanticLabel: 'Sales',
            categories: months,
            series: one,
          ),
          GlassLineChart,
        ),
        (
          const GlassHeatmap(
            semanticLabel: 'Sales',
            rowLabels: ['North', 'South'],
            columnLabels: months,
            values: [
              [1, 2, 3, 4],
              [4, 3, 2, 1],
            ],
          ),
          GlassHeatmap,
        ),
      ]) {
        for (final desktop in [false, true]) {
          await t.pumpWidget(const SizedBox());
          final child = SizedBox(width: 400, height: 220, child: chart);
          await t.pumpWidget(
            stage(
              desktop
                  ? GlassSizes.desktop(child: child)
                  : GlassSizes.touch(child: child),
              color: _white,
            ),
          );
          await t.pumpAndSettle();
          final g = await t.startGesture(t.getCenter(find.byType(what)));
          await t.pump(const Duration(milliseconds: 150));
          final callout = find.byType(GlassChartCallout);
          expect(
            [
              for (final p in t.renderObjectList<RenderParagraph>(
                find.descendant(of: callout, matching: find.byType(RichText)),
              ))
                p.text.style!.fontSize,
            ],
            desktop ? [11, 15] : [12, 20],
            reason: '$what, desktop $desktop',
          );
          expect(t.getSize(callout).height, desktop ? 44 : 53, reason: '$what');
          await g.up();
          await t.pump();
        }
      }
    },
  );

  testWidgets(
    "in the dark a callout's value is white and its name the secondary grey, on a grey that covers what lies over the chart",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(sales(), color: _black, brightness: Brightness.dark),
      );
      await t.pumpAndSettle();
      await hold(t, const Offset(200, 250));
      expect(
        t.renderObject<RenderParagraph>(find.text('1,240')).text.style!.color,
        _white,
      );
      expect(
        t.renderObject<RenderParagraph>(find.text('Mar')).text.style!.color,
        const Color(0x99EBEBF5),
      );
      final fill = t.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlassChartCallout),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((fill.decoration as BoxDecoration).color, const Color(0xFF2A2A2C));
    },
  );

  testWidgets(
    'a sparkline runs from its least value to its greatest, with no axes',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          const SizedBox(
            width: 120,
            height: 36,
            child: GlassSparkline(
              semanticLabel: 'Sales',
              values: [820, 1640, 1200],
            ),
          ),
          color: _white,
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      var top = 999, bottom = 0, grey = 0;
      for (var y = 200; y < 280; y++) {
        for (var x = 150; x < 290; x++) {
          final c = seen.colour(Offset(x + .5, y + .5));
          if (_isBlue(c)) {
            if (y < top) top = y;
            if (y > bottom) bottom = y;
          } else if (c[0] < 240 && (c[0] - c[2]).abs() < 8) {
            grey++;
          }
        }
      }
      expect(
        top,
        lessThanOrEqualTo(223),
        reason: 'the greatest at the top: $top',
      );
      expect(
        bottom,
        greaterThanOrEqualTo(256),
        reason: 'the least at the foot: $bottom',
      );
      expect(grey, 0, reason: 'no grid, no labels');
    },
  );

  testWidgets("a sparkline wears the page's accent", (t) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        const SizedBox(
          width: 120,
          height: 36,
          child: GlassSparkline(
            semanticLabel: 'Sales',
            values: [820, 1640, 1200],
          ),
        ),
        color: _white,
        accent: GlassAccent.from(const Color(0xFFFF383C)),
      ),
    );
    await t.pumpAndSettle();
    final seen = await see(t);
    var red = 0, blue = 0;
    for (var y = 200; y < 280; y++) {
      for (var x = 150; x < 290; x++) {
        final c = seen.colour(Offset(x + .5, y + .5));
        if (c[0] > 200 && c[1] < 120 && c[2] < 120) red++;
        if (_isBlue(c)) blue++;
      }
    }
    expect(red, greaterThan(20));
    expect(blue, 0);
  });

  // Pie, scatter and heatmap.
  bool green(List<int> c) => c[1] > 180 && c[0] < 90 && c[2] < 120;
  const spend = [
    GlassPieSlice(label: 'Rent', value: 1200),
    GlassPieSlice(label: 'Food', value: 600),
    GlassPieSlice(label: 'Travel', value: 400),
    GlassPieSlice(label: 'Books', value: 150),
    GlassPieSlice(label: 'Other', value: 250),
  ];
  int? slice;
  Widget donut({bool enabled = true, List<GlassPieSlice> slices = spend}) =>
      SizedBox(
        width: 400,
        height: 320,
        child: GlassPieChart(
          semanticLabel: 'Spending',
          innerRadius: .618,
          angularInset: 1.5,
          cornerRadius: 5,
          slices: slices,
          enabled: enabled,
          onSelected: (i) => slice = i,
        ),
      );
  // A place on the donut [turn] of the way round from twelve o'clock, [r] from its middle: 400 by 320 less a legend line of 16.96 at 11
  // points makes a ring of 151.5 round 220, 231.5.
  Offset round(double turn, double r) => Offset(
    220 + r * math.sin(turn * 2 * math.pi),
    231.5 - r * math.cos(turn * 2 * math.pi),
  );

  testWidgets(
    "a donut runs from twelve o'clock in the system's colours; a finger held picks a slice and fades the others",
    (t) async {
      slice = null;
      await ready(t);
      await t.pumpWidget(stage(donut(), color: _white));
      await t.pumpAndSettle();
      var seen = await see(t);
      expect(
        _isBlue(seen.colour(round(.23, 122))),
        isTrue,
        reason: "Rent first, from twelve o'clock",
      );
      expect(
        green(seen.colour(round(.577, 122))),
        isTrue,
        reason: 'Food next, clockwise',
      );
      expect(seen.colour(round(.23, 60)), [255, 255, 255], reason: 'the hole');
      expect(seen.colour(round(0, 122)), [
        255,
        255,
        255,
      ], reason: 'the slices stand apart at twelve');
      await t.tapAt(round(.577, 122));
      await t.pumpAndSettle();
      expect(slice, isNull, reason: "Apple's picks nothing on a tap");
      final g = await t.startGesture(round(.577, 122));
      await t.pump(const Duration(milliseconds: 150));
      expect(slice, 1);
      seen = await see(t);
      expect(
        seen.colour(round(.23, 122))[0],
        greaterThan(150),
        reason: 'Rent faded to 30 %',
      );
      expect(
        green(seen.colour(round(.577, 122))),
        isTrue,
        reason: 'Food as it was',
      );
      await g.up();
      await t.pump();
      expect(slice, isNull);
      expect(_isBlue((await see(t)).colour(round(.23, 122))), isTrue);
    },
  );

  testWidgets(
    "in the dark the slices take the system's dark colours round a black hole",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(donut(), color: _black, brightness: Brightness.dark),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      void near(List<int> c, List<int> want, String what) => expect(
        [for (var i = 0; i < 3; i++) (c[i] - want[i]).abs() <= 4]
            .every((ok) => ok),
        isTrue,
        reason: '$what: $c, not $want',
      );
      near(seen.colour(round(.23, 122)), [
        0,
        145,
        255,
      ], 'Rent in the dark blue');
      near(seen.colour(round(.577, 122)), [
        48,
        209,
        88,
      ], 'Food in the dark green');
      near(seen.colour(round(.23, 60)), [0, 0, 0], 'the hole');
      near(seen.colour(round(0, 122)), [
        0,
        0,
        0,
      ], 'the slices stand apart at twelve');
    },
  );

  testWidgets(
    'right to left, the slices run the other way round; one slice is a whole ring; none draw nothing',
    (t) async {
      await ready(t);
      await t.pumpWidget(stage(donut(), color: _white, way: TextDirection.rtl));
      await t.pumpAndSettle();
      var seen = await see(t);
      expect(
        _isBlue(seen.colour(round(-.23, 122))),
        isTrue,
        reason: 'Rent from twelve to the left',
      );
      expect(green(seen.colour(round(-.577, 122))), isTrue);
      await t.pumpWidget(
        stage(
          donut(slices: const [GlassPieSlice(label: 'Rent', value: 1200)]),
          color: _white,
        ),
      );
      await t.pumpAndSettle();
      seen = await see(t);
      expect(
        _isBlue(seen.colour(round(0, 122))),
        isTrue,
        reason: 'no gap at twelve',
      );
      await t.pumpWidget(stage(donut(slices: const []), color: _white));
      await t.pumpAndSettle();
      final empty = await see(t);
      await t.pumpWidget(
        stage(const SizedBox(width: 400, height: 320), color: _white),
      );
      expect(empty.changed(await see(t), by: 2), Rect.zero);
    },
  );

  testWidgets(
    'the keyboard steps through the slices, a screen reader hears them, and a donut that cannot be used picks nothing',
    (t) async {
      slice = null;
      final heard = t.ensureSemantics();
      await ready(t);
      await t.pumpWidget(stage(donut(), color: _white));
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      final first = slice;
      expect(first, isNotNull);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pumpAndSettle();
      expect(slice, first! + 1);
      expect(find.bySemanticsLabel(RegExp('Spending')), findsOneWidget);
      heard.dispose();
      await t.pumpWidget(stage(donut(enabled: false), color: _white));
      await t.pumpAndSettle();
      slice = null;
      await hold(t, round(.577, 122));
      expect(slice, isNull);
    },
  );

  testWidgets('a legend that does not fit on a line wraps into columns', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(stage(donut(), color: _white, text: 40 / 17));
    await t.pumpAndSettle();
    final seen = await see(t);
    bool red(List<int> c) => c[0] > 220 && c[1] < 90 && c[2] < 90;
    double? blueDot, redDot;
    for (var y = 300; y < 400 && (blueDot == null || redDot == null); y++) {
      for (var x = 20; x < 40; x++) {
        final c = seen.colour(Offset(x + .5, y + .5));
        if (blueDot == null && _isBlue(c)) blueDot = y.toDouble();
        if (redDot == null && red(c)) redDot = y.toDouble();
      }
    }
    expect(blueDot, isNotNull, reason: "Rent's dot at the start");
    expect(redDot, isNotNull, reason: "Other's dot under it, on the next line");
    expect(redDot! - blueDot!, greaterThan(30));
  });

  testWidgets(
    "points lie on x's ticks past the values, and a finger held picks the nearest",
    (t) async {
      RawChartPointRef? point;
      await ready(t);
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 400,
            height: 300,
            child: GlassScatterChart(
              semanticLabel: 'Height and stride',
              includesZero: false,
              series: const [
                GlassChartSeries(
                  label: 'Walkers',
                  x: [150, 170, 196],
                  values: [57, 70, 76],
                ),
                GlassChartSeries(
                  label: 'Runners',
                  x: [160, 180],
                  values: [100, 126],
                ),
              ],
              onSelected: (p) => point = p,
            ),
          ),
          color: _white,
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      double? left;
      var y0 = 0.0;
      for (var y = 90; y < 390 && left == null; y++) {
        for (var x = 20; x < 420; x++) {
          if (_isBlue(seen.colour(Offset(x + .5, y + .5))) &&
              (left == null || x < left)) {
            left = x.toDouble();
            y0 = y.toDouble();
          }
        }
      }
      // The lowest walker is the first, at 150: a sixth of the way along 140 to 200, not at the plot's start.
      var low = (x: 0.0, y: 0.0);
      // Over the plot's foot (300 high less the labels' row and the legend's: 35 points).
      for (var y = 90; y < 350; y++) {
        for (var x = 20; x < 420; x++) {
          if (_isBlue(seen.colour(Offset(x + .5, y + .5))) && y > low.y) {
            low = (x: x.toDouble(), y: y.toDouble());
          }
        }
      }
      expect(left, isNotNull, reason: 'blue points, at $y0');
      expect(
        low.x,
        greaterThan(70),
        reason: '150 lies past 140, where the plot starts',
      );
      await hold(t, Offset(low.x, low.y - 3));
      expect(point, const RawChartPointRef(0, 0));
      expect(find.text('150'), findsOneWidget);
      expect(find.text('Walkers 57'), findsOneWidget);
    },
  );

  Widget busy({
    TextDirection? way,
    bool enabled = true,
    ValueChanged<RawHeatmapCell?>? onSelected,
  }) => SizedBox(
    width: 400,
    height: 240,
    child: GlassHeatmap(
      semanticLabel: 'Busy',
      rowLabels: const ['Mon', 'Tue'],
      columnLabels: const ['9', '10', '11'],
      values: const [
        [0, 5, 9],
        [9, null, 2],
      ],
      enabled: enabled,
      onSelected: onSelected,
    ),
  );

  testWidgets(
    'a heatmap colours its cells from pale to full, leaves an empty cell empty, and a finger held picks a cell',
    (t) async {
      RawHeatmapCell? cell;
      await ready(t);
      await t.pumpWidget(
        stage(busy(onSelected: (c) => cell = c), color: _white),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      // 240 high less 58.33 under the grid: rows of 90.83. The names' three letters are 33 wide and end 8 before it: columns of 119.67 from 61.
      const columns = [120.8, 240.5, 360.2], rows = [165.4, 256.3];
      expect(seen.colour(Offset(columns[2], rows[0])), [
        0,
        136,
        255,
      ], reason: 'the greatest the full blue');
      final least = seen.colour(Offset(columns[0], rows[0]));
      expect(
        least[0],
        inInclusiveRange(195, 225),
        reason: 'the least a pale blue: $least',
      );
      expect(seen.colour(Offset(columns[1], rows[1])), [
        255,
        255,
        255,
      ], reason: 'no value, no cell');
      await t.tapAt(Offset(columns[0], rows[1]));
      await t.pumpAndSettle();
      expect(cell, isNull);
      await hold(t, Offset(columns[0], rows[1]));
      expect(cell, const RawHeatmapCell(1, 0));
      expect(find.text('Tue, 9'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
    },
  );

  testWidgets(
    'in the dark a heatmap runs from a deep blue up to the full dark blue, an empty cell black',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(busy(), color: _black, brightness: Brightness.dark),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      const columns = [120.8, 240.5, 360.2], rows = [165.4, 256.3];
      final full = seen.colour(Offset(columns[2], rows[0])),
          least = seen.colour(Offset(columns[0], rows[0]));
      expect(
        [
          for (var i = 0; i < 3; i++) (full[i] - [0, 145, 255][i]).abs() <= 4,
        ].every((ok) => ok),
        isTrue,
        reason: 'the greatest the full dark blue: $full',
      );
      expect(
        least.reduce(math.max),
        lessThan(150),
        reason: 'the least deep toward the black, not pale: $least',
      );
      expect(
        least[2],
        greaterThan(least[0] + 20),
        reason: 'still blue: $least',
      );
      expect(seen.colour(Offset(columns[1], rows[1])), [
        0,
        0,
        0,
      ], reason: 'no value, no cell');
    },
  );

  for (final way in TextDirection.values) {
    testWidgets(
      "a heatmap's row names end 8 before its grid, on their rows' middles, each cell .9 of its place in the middle of it, ${way.name}",
      (t) async {
        await ready(t);
        await t.pumpWidget(stage(busy(), color: _white, way: way));
        await t.pumpAndSettle();
        final seen = await see(t),
            box = t.getRect(find.byType(GlassHeatmap)),
            rtl = way == TextDirection.rtl;
        // How far from the reading start, and how far down.
        List<int> at(double x, double y) => seen.colour(
          Offset(rtl ? box.right - x : box.left + x, box.top + y),
        );
        bool blue(List<int> c) => c[2] - c[0] > 30;
        bool grey(List<int> c) => c[0] < 200 && !blue(c);
        // The test font's letters are boxes of 11 points: 'Mon' from 0 to 33, the grid from 41.
        const wide = 359 / 3, high = (240 - 58.33) / 2;
        for (var r = 0; r < 2; r++) {
          final middle = (r + .5) * high;
          var first = -1.0, last = -1.0;
          for (var y = r * high + 1; y < (r + 1) * high; y++) {
            if (!grey(at(31, y))) continue;
            if (first < 0) first = y;
            last = y;
          }
          expect(
            (first + last) / 2,
            closeTo(middle, 3),
            reason: 'the name on the middle of row $r',
          );
          expect(grey(at(3, middle)), isTrue, reason: 'its first letter');
          for (var x = 35.0; x < 41 + .05 * wide - 1; x++) {
            expect(at(x, middle), [
              255,
              255,
              255,
            ], reason: 'nothing between the name and its first cell, at $x');
          }
          expect(blue(at(41 + .05 * wide + 2, middle)), isTrue);
          expect(blue(at(41 + .95 * wide - 2, middle)), isTrue);
          expect(at(41 + wide, middle), [255, 255, 255]);
          expect(blue(at(41 + wide / 2, r * high + .05 * high + 2)), isTrue);
          expect(blue(at(41 + wide / 2, r * high + .95 * high - 2)), isTrue);
        }
        // No line in the gap between the rows.
        for (var x = 1.0; x < 399; x++) {
          expect(at(x, high), [255, 255, 255], reason: 'between rows at $x');
        }
      },
    );
  }

  testWidgets(
    "a heatmap's long row names take two fifths of it at the most, cut short",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          const SizedBox(
            width: 400,
            height: 240,
            child: GlassHeatmap(
              semanticLabel: 'Hours',
              values: [
                [9, 9],
              ],
              min: 0,
              rowLabels: ['A name of a row that would leave no room'],
              columnLabels: ['a', 'b'],
              showLegend: false,
            ),
          ),
          color: _white,
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t), box = t.getRect(find.byType(GlassHeatmap));
      double? first;
      for (var x = 0.0; x < 400 && first == null; x++) {
        final c = seen.colour(box.topLeft + Offset(x, 60));
        if (c[2] - c[0] > 30) first = x;
      }
      expect(first, closeTo(160 + .05 * 120, 2));
    },
  );

  testWidgets('a picked cell has a ring round it', (t) async {
    await ready(t);
    await t.pumpWidget(stage(busy(), color: _white));
    await t.pumpAndSettle();
    const wide = 359 / 3, high = (240 - 58.33) / 2;
    final box = t.getRect(find.byType(GlassHeatmap)),
        middle = box.topLeft + const Offset(41 + 1.5 * wide, high / 2),
        edge = middle - const Offset(.45 * wide + 1, 0);
    expect((await see(t)).at(edge), greaterThan(250));
    final finger = await t.startGesture(middle);
    await t.pump(const Duration(milliseconds: 700));
    await t.pumpAndSettle();
    expect((await see(t)).at(edge), lessThan(80));
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    "a heatmap's column names never touch: where they don't fit, every second or third one, as Swift Charts strides an axis",
    (t) async {
      // They once ran together ('10111213...').
      Future<List<(double, double)>> hours(
        double text, {
        double width = 408,
      }) async {
        await t.pumpWidget(
          stage(
            SizedBox(
              // A week of hours, 408 by 260.
              width: width,
              height: 260,
              child: GlassHeatmap(
                semanticLabel: 'Busy',
                rowLabels: _days,
                columnLabels: [for (var h = 8; h <= 19; h++) '$h'],
                values: [
                  for (var r = 0; r < 7; r++)
                    [for (var c = 0; c < 12; c++) ((r + c) % 10).toDouble()],
                ],
                showLegend: false,
              ),
            ),
            color: _white,
            text: text,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        // The names' lowest row of ink: the hours under the grid.
        for (var y = 479; y > 60; y--) {
          final runs = <(double, double)>[];
          int? from;
          for (var x = 0; x <= 440; x++) {
            final c = x < 440
                ? seen.colour(Offset(x + .5, y + .5))
                : const [255, 255, 255];
            final ink = c[0] < 200 && (c[2] - c[0]).abs() < 40;
            if (ink && from == null) from = x;
            if (!ink && from != null) {
              // Letters are set on whole points on Linux: the two of an hour can lie one apart.
              if (runs.isNotEmpty && from - runs.last.$2 <= 1) {
                runs.last = (runs.last.$1, x.toDouble());
              } else {
                runs.add((from.toDouble(), x.toDouble()));
              }
              from = null;
            }
          }
          if (runs.isNotEmpty) return runs;
        }
        return const [];
      }

      await ready(t);
      // Apple's label sizes at body 17, 33 and 53: 11, 24.2 and 40.3 points; at each, charts from 200 to 432 wide, so that some hours only
      // just fit their columns. Between names, at least a quarter of their size.
      for (final (text, size) in [
        (1.0, 11.0),
        (33 / 17, 24.2),
        (53 / 17, 40.3),
      ]) {
        for (var width = 200.0; width <= 432; width += 4) {
          final runs = await hours(text, width: width);
          expect(runs, isNotEmpty, reason: 'hours shown at $text, $width wide');
          for (final (from, to) in runs) {
            // The test font draws each letter as a box an em wide: no run is longer than one two-letter hour.
            expect(
              to - from,
              lessThanOrEqualTo(2 * size + 2),
              reason: 'names run together at $text, $width wide: $runs',
            );
          }
          for (var i = 1; i < runs.length; i++) {
            expect(
              runs[i].$1 - runs[i - 1].$2,
              greaterThanOrEqualTo(size / 4 - 1),
              reason: 'too close at $text, $width wide: $runs',
            );
          }
        }
      }
      expect((await hours(1)).length, 12, reason: 'every hour where they fit');
    },
  );

  testWidgets(
    "a heatmap's key names its two ends, and what is between them where the names don't touch",
    (t) async {
      await ready(t);
      // The ink of the key's names, the lowest on the page, from left to right.
      Future<List<(double, double)>> names(
        double text,
        List<String> all,
      ) async {
        await t.pumpWidget(
          stage(
            SizedBox(
              width: 400,
              height: 420,
              child: GlassHeatmap(
                semanticLabel: 'Busy',
                rowLabels: const ['A'],
                columnLabels: const ['B', 'C'],
                values: const [
                  [0, 15],
                ],
                valueFormat: RawChartValueFormat.custom(
                  (v, _, _) => all[v ~/ 5],
                ),
              ),
            ),
            color: _white,
            text: text,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        for (var y = 479; y > 60; y--) {
          final runs = <(double, double)>[];
          for (var x = 0; x < 440; x++) {
            final c = seen.colour(Offset(x + .5, y + .5));
            if (c[0] >= 200 || (c[2] - c[0]).abs() >= 40) continue;
            if (runs.isNotEmpty && x - runs.last.$2 <= 1) {
              runs.last = (runs.last.$1, x + 1);
            } else {
              runs.add((x.toDouble(), x + 1));
            }
          }
          if (runs.isNotEmpty) return runs;
        }
        return const [];
      }

      // The test font draws each letter as a box an em wide: 11 points, and 24.2 at 33.
      const short = ['0', '3', '6', '9'], long = ['0', '5000', '9000', '15000'];
      for (final (text, size, all, shown) in [
        (1.0, 11.0, short, 4),
        (33 / 17, 24.2, short, 4),
        (1.0, 11.0, long, 2),
        (33 / 17, 24.2, long, 2),
      ]) {
        final runs = await names(text, all), why = '$all at $text: $runs';
        expect(runs, hasLength(shown), reason: why);
        final (first, last) = (runs.first, runs.last);
        expect(
          last.$2 - last.$1,
          closeTo(all.last.length * size, 2),
          reason: why,
        );
        // In the middles of the key's two ends, 120 apart.
        expect(
          (last.$1 + last.$2 - first.$1 - first.$2) / 2,
          closeTo(120, 1.5),
          reason: why,
        );
        for (var i = 1; i < runs.length; i++) {
          expect(
            runs[i].$1 - runs[i - 1].$2,
            greaterThanOrEqualTo(size / 4 - 1),
            reason: why,
          );
        }
      }
    },
  );

  testWidgets(
    "a heatmap's row names never touch: rows grow to their names' height where they may, else every second name",
    (t) async {
      // The days' names, each taller than its row, once ran into one another.
      Widget week(Widget Function(Widget chart) holder) => holder(
        GlassHeatmap(
          semanticLabel: 'Busy',
          rowLabels: _days,
          columnLabels: [for (var h = 8; h <= 19; h++) '$h'],
          values: [
            for (var r = 0; r < 7; r++)
              [for (var c = 0; c < 12; c++) ((r + c) % 10).toDouble()],
          ],
          showLegend: false,
        ),
      );
      // The names' first letters, at the chart's reading start (they are all as wide): the rows of ink down there, as runs.
      Future<List<(double, double)>> names() async {
        final seen = await see(t),
            at = t.getTopLeft(find.byType(GlassHeatmap)).dx + 4;
        final runs = <(double, double)>[];
        int? from;
        for (var y = 0; y <= 480; y++) {
          final c = y < 480
              ? seen.colour(Offset(at + .5, y + .5))
              : const [255, 255, 255];
          final ink = c[0] < 200 && (c[2] - c[0]).abs() < 40;
          if (ink && from == null) from = y;
          if (!ink && from != null) {
            runs.add((from.toDouble(), y.toDouble()));
            from = null;
          }
        }
        return runs;
      }

      void apart(List<(double, double)> runs, double size, String where) {
        expect(runs.length, greaterThanOrEqualTo(2), reason: '$where: $runs');
        for (final (from, to) in runs) {
          // The test font's letters are boxes an em high: no run is taller than one name.
          expect(
            to - from,
            lessThanOrEqualTo(size + 2),
            reason: 'names run into one another $where: $runs',
          );
        }
        for (var i = 1; i < runs.length; i++) {
          // A quarter of their size apart, less the pixel each box's edge rounds to.
          expect(
            runs[i].$1 - runs[i - 1].$2,
            greaterThanOrEqualTo(size / 4 - 2),
            reason: 'names too close $where: $runs',
          );
        }
      }

      await ready(t);
      // Apple's AX5 label size: 40.3 points.
      const text = 53 / 17, size = 40.3;
      // In a card that lets it grow, the chart grows past its 260 points and keeps all seven names.
      await t.pumpWidget(
        stage(
          week(
            (chart) => SizedBox(
              width: 408,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 260),
                child: chart,
              ),
            ),
          ),
          color: _white,
          text: text,
        ),
      );
      await t.pumpAndSettle();
      expect(t.getSize(find.byType(GlassHeatmap)).height, greaterThan(260));
      final grown = await names();
      apart(grown, size, 'grown');
      expect(grown, hasLength(7), reason: 'every day named');
      // In a box held at 260 points, every second or third name.
      await t.pumpWidget(
        stage(
          week((chart) => SizedBox(width: 408, height: 260, child: chart)),
          color: _white,
          text: text,
        ),
      );
      await t.pumpAndSettle();
      apart(await names(), size, 'held');
    },
  );

  testWidgets(
    'right to left the first column is at the right; at large text the cells keep their height',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          busy(way: TextDirection.rtl),
          color: _white,
          way: TextDirection.rtl,
        ),
      );
      await t.pumpAndSettle();
      var seen = await see(t);
      expect(seen.colour(const Offset(79.8, 165.4)), [
        0,
        136,
        255,
      ], reason: '11, the greatest, at the left');
      await t.pumpWidget(stage(busy(), color: _white, text: 53 / 17));
      await t.pumpAndSettle();
      seen = await see(t);
      var tall = 0;
      for (var x = 300; x < 420; x += 2) {
        var run = 0;
        for (var y = 120; y < 360; y++) {
          if (_isBlue(seen.colour(Offset(x + .5, y + .5)))) run++;
        }
        tall = math.max(tall, run);
      }
      expect(
        tall,
        greaterThan(20),
        reason: 'the cells keep their height: $tall',
      );
    },
  );
}

/// A chart along numbers whose labels all say [words].
Widget _along(String words, TextDirection way) => stage(
  SizedBox(
    width: 400,
    height: 260,
    child: GlassLineChart(
      semanticLabel: 'Hours',
      formatX: (x) => words,
      series: const [
        GlassChartSeries(label: 'Hours', values: [1, 2, 3], x: [0, 35, 70]),
      ],
    ),
  ),
  color: _white,
  way: way,
);
