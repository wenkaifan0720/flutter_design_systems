// RawChartBounds: a chart and its key in any box, and a scatter's extremes
// inside its plot.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _plot = ValueKey('plot');
const _key = ValueKey('key');

Widget _chart({double plot = 200}) => RawChartBounds(
  plotHeight: plot,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(
        child: SizedBox(key: _plot, height: plot),
      ),
      const Row(
        key: _key,
        children: [
          SizedBox(width: 24, height: 40),
          Flexible(child: SizedBox(width: 60)),
        ],
      ),
    ],
  ),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double? width,
  double? height,
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(
  Directionality(
    textDirection: direction,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(width: width, height: height, child: child),
    ),
  ),
);

void main() {
  group('RawChartBounds', () {
    testWidgets('with the room its child wants, it changes nothing', (
      tester,
    ) async {
      await _pump(tester, _chart(), width: 300);
      expect(tester.getSize(find.byType(RawChartBounds)), const Size(300, 240));
      expect(tester.getSize(find.byKey(_plot)), const Size(300, 200));
      expect(find.byType(RawChartBounds), isNot(paints..clipRect()));
    });

    testWidgets('short of height, the plot gives way first, then it is cut', (
      tester,
    ) async {
      await _pump(tester, _chart(), width: 300, height: 180);
      expect(tester.getSize(find.byKey(_plot)).height, 140);
      expect(tester.getBottomLeft(find.byKey(_key)).dy, 180);
      expect(find.byType(RawChartBounds), isNot(paints..clipRect()));

      await _pump(tester, _chart(), width: 300, height: 100);
      expect(tester.getSize(find.byKey(_plot)).height, 96);
      expect(tester.getSize(find.byType(RawChartBounds)).height, 100);
      expect(
        find.byType(RawChartBounds),
        paints..clipRect(rect: const Rect.fromLTWH(0, 0, 300, 100)),
      );
    });

    testWidgets('a plot as tall as its width makes it gives way too', (
      tester,
    ) async {
      const chart = RawChartBounds(
        plotAspectRatio: 1.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: AspectRatio(
                aspectRatio: 1.5,
                child: SizedBox.expand(key: _plot),
              ),
            ),
            SizedBox(key: _key, height: 40),
          ],
        ),
      );
      await _pump(tester, chart, width: 300);
      expect(tester.getSize(find.byType(RawChartBounds)), const Size(300, 240));
      await _pump(tester, chart, width: 300, height: 180);
      expect(tester.getSize(find.byKey(_plot)).height, 140);
      expect(tester.getBottomLeft(find.byKey(_key)).dy, 180);
      await _pump(tester, chart, width: 300, height: 100);
      expect(tester.getSize(find.byKey(_plot)).height, 96);
    });

    testWidgets('narrow, it keeps the reading start', (tester) async {
      for (final direction in TextDirection.values) {
        await _pump(tester, _chart(), width: 10, direction: direction);
        expect(tester.takeException(), isNull);
        final box = tester.getRect(find.byType(RawChartBounds));
        final plot = tester.getRect(find.byKey(_plot));
        expect(box.width, 10);
        expect(plot.width, 48);
        if (direction == TextDirection.ltr) {
          expect(plot.left, box.left);
        } else {
          expect(plot.right, box.right);
        }
      }
    });

    testWidgets('no box is too small', (tester) async {
      for (var side = 0.0; side <= 80; side += 4) {
        for (final (width, height) in [
          (side, null),
          (side, side),
          (300.0, side),
        ]) {
          await _pump(tester, _chart(), width: width, height: height);
          expect(tester.takeException(), isNull, reason: '$width by $height');
        }
      }
    });

    testWidgets('an IntrinsicHeight and a baseline read through it', (
      tester,
    ) async {
      await _pump(
        tester,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _chart()),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
        width: 300,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(RawChartBounds)), const Size(150, 240));
    });
  });

  group("a scatter's extremes", () {
    late RawChartDetails details;

    Widget scatter(List<RawChartPoint> points) => SizedBox(
      width: 300,
      height: 200,
      child: RawChart(
        semanticLabel: 'Times',
        picking: RawChartPicking.nearest,
        yIncludesZero: false,
        series: [RawChartSeries(label: 'Days', points: points)],
        builder: (context, d) {
          details = d;
          return const SizedBox();
        },
      ),
    );

    testWidgets('stand clear of the plot when they land on round ticks', (
      tester,
    ) async {
      await _pump(
        tester,
        scatter(const [RawChartPoint(20, 40), RawChartPoint(120, 160)]),
      );
      final plot = details.plotArea;
      for (final p in const [RawChartPointRef(0, 0), RawChartPointRef(0, 1)]) {
        final at = details.positionOf(p);
        expect(at.dx, inInclusiveRange(plot.left + 8, plot.right - 8));
        expect(at.dy, inInclusiveRange(plot.top + 8, plot.bottom - 8));
      }
      // The ticks are the round ones the data reaches, none past them.
      expect(details.xTicks.first.value, 20);
      expect(details.xTicks.last.value, 120);
      expect(details.yTicks.first.value, 40);
      expect(details.yTicks.last.value, 160);
      for (final tick in details.xTicks) {
        expect(tick.position, closeTo(details.x.map(tick.value), 1e-6));
      }
    });

    testWidgets('well inside them, change nothing', (tester) async {
      await _pump(
        tester,
        scatter(const [RawChartPoint(28, 48), RawChartPoint(112, 152)]),
      );
      final plot = details.plotArea;
      expect(details.xTicks.first.position, closeTo(plot.left, 1e-6));
      expect(details.xTicks.last.position, closeTo(plot.right, 1e-6));
    });
  });
}
