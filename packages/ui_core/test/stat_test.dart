// RawStat: a figure, its move and its sentiment, said as one sentence.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawStatDetails? _last;

Widget _tile(RawStatDetails d) {
  _last = d;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(d.label),
      Text(d.value, style: const TextStyle(fontSize: 28)),
      if (d.signedChange case final c?) Text('$c '),
    ],
  );
}

void main() {
  testWidgets('one node: the name, the figure, the move in words and what '
      'it is measured against', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        Center(
          child: RawStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: RawStatTrend.up,
            comparison: 'vs last month',
            builder: (context, d) => _tile(d),
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(RawStat));
    expect(node.label, 'Revenue');
    expect(node.value, r'$12,400, up 12%, vs last month');
    // The painted arrow and change are not read on their own.
    expect(find.bySemanticsLabel(RegExp(r'\+12%')), findsNothing);
    expect(_last!.signedChange, '+12%');
    expect(_last!.sentiment, RawStatSentiment.positive);
    handle.dispose();
  });

  testWidgets('down, held and no change; a fall where less is better is '
      'good news', (tester) async {
    final handle = tester.ensureSemantics();
    Future<RawStatDetails> pump({
      String? change,
      RawStatTrend? trend,
      bool increaseIsPositive = true,
    }) async {
      await tester.pumpWidget(
        harness(
          Center(
            child: RawStat(
              label: 'Errors',
              value: '42',
              change: change,
              trend: trend,
              increaseIsPositive: increaseIsPositive,
              builder: (context, d) => _tile(d),
            ),
          ),
        ),
      );
      return _last!;
    }

    var d = await pump(change: '3%', trend: RawStatTrend.down);
    expect(d.signedChange, '−3%');
    expect(d.sentiment, RawStatSentiment.negative);
    expect(tester.getSemantics(find.byType(RawStat)).value, '42, down 3%');

    d = await pump(
      change: '3%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
    );
    expect(d.sentiment, RawStatSentiment.positive);

    d = await pump(
      change: '8%',
      trend: RawStatTrend.up,
      increaseIsPositive: false,
    );
    expect(d.sentiment, RawStatSentiment.negative);

    d = await pump(change: '0%', trend: RawStatTrend.flat);
    expect(d.signedChange, '0%');
    expect(d.sentiment, RawStatSentiment.neutral);
    expect(tester.getSemantics(find.byType(RawStat)).value, '42, no change');

    d = await pump();
    expect(d.change, isNull);
    expect(d.trend, isNull);
    expect(d.signedChange, isNull);
    expect(d.sentiment, RawStatSentiment.neutral);
    expect(tester.getSemantics(find.byType(RawStat)).value, '42');
    handle.dispose();
  });

  test('changeOf: a share of the old figure, or the difference, and a change '
      'too small to write is none', () {
    const en = DefaultRawWidgetsLocalizations();
    expect(RawStat.changeOf(100, 112, en), (
      change: '12%',
      trend: RawStatTrend.up,
    ));
    expect(RawStat.changeOf(200, 194, en), (
      change: '3%',
      trend: RawStatTrend.down,
    ));
    expect(RawStat.changeOf(1000, 1001, en), (
      change: '0%',
      trend: RawStatTrend.flat,
    ));
    expect(RawStat.changeOf(1000, 1001, en, fractionDigits: 1), (
      change: '0.1%',
      trend: RawStatTrend.up,
    ));
    expect(
      RawStat.changeOf(
        1200,
        1600,
        en,
        asShare: false,
        format: const RawChartValueFormat(prefix: r'$'),
      ),
      (change: r'$400', trend: RawStatTrend.up),
    );
    // From zero no share exists: the difference.
    expect(RawStat.changeOf(0, 5, en), (change: '5', trend: RawStatTrend.up));
  });

  testWidgets('the words and digits follow the app\'s language', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final ar = RawWidgetsLocalizations.forLocale(const Locale('ar'));
    final change = RawStat.changeOf(100, 112, ar);
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('ar'),
        delegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: RawStat(
            label: 'الإيرادات',
            value: '١٢٬٤٠٠',
            change: change.change,
            trend: change.trend,
            builder: (context, d) => _tile(d),
          ),
        ),
      ),
    );
    expect(change.change, '١٢٪؜');
    expect(
      tester.getSemantics(find.byType(RawStat)).value,
      '١٢٬٤٠٠، ارتفاع ١٢٪؜',
    );
    handle.dispose();
  });

  testWidgets('right to left and at 200% text: the builder lays it out', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: SizedBox(
            width: 220,
            child: RawStat(
              label: 'Revenue',
              value: r'$12,400',
              change: '12%',
              trend: RawStatTrend.up,
              builder: (context, d) => _tile(d),
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text(r'$12,400'), findsOneWidget);
  });
  testWidgets('value parts: figures and units for the builder; the reader '
      'still hears the whole value', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        Center(
          child: RawStat(
            label: 'Focus time',
            value: '15h 45m',
            valueParts: const [
              RawStatValuePart('15'),
              RawStatValuePart.unit('h'),
              RawStatValuePart(' 45'),
              RawStatValuePart.unit('m'),
            ],
            builder: (context, d) => _tile(d),
          ),
        ),
      ),
    );
    expect(_last!.valueParts, hasLength(4));
    expect(_last!.valueParts[1], const RawStatValuePart.unit('h'));
    expect(_last!.valueParts.where((p) => p.isUnit), hasLength(2));
    expect(tester.getSemantics(find.byType(RawStat)).value, '15h 45m');
    // Without parts: the value as one figure.
    await tester.pumpWidget(
      harness(
        Center(
          child: RawStat(
            label: 'Revenue',
            value: r'$12,400',
            builder: (context, d) => _tile(d),
          ),
        ),
      ),
    );
    expect(_last!.valueParts, const [RawStatValuePart(r'$12,400')]);
    handle.dispose();
  });

  testWidgets('a row of stats aligned by baseline lines up the figures where '
      'a name wraps', (tester) async {
    Widget stat(String label) => SizedBox(
      width: 90,
      child: RawStat(
        label: label,
        value: '42',
        builder: (context, d) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(d.label, style: const TextStyle(fontSize: 12)),
            RawStatValue(
              child: Text(
                d.value,
                key: ValueKey(label),
                style: const TextStyle(fontSize: 28),
              ),
            ),
            const Text('vs last week', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
    await tester.pumpWidget(
      harness(
        Center(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisSize: MainAxisSize.min,
            children: [
              stat('Users'),
              stat('Average session length across all devices'),
            ],
          ),
        ),
      ),
    );
    final a = tester.getRect(find.byKey(const ValueKey('Users')));
    final b = tester.getRect(
      find.byKey(const ValueKey('Average session length across all devices')),
    );
    expect(b.top - a.top, 0);
    // The wrapped name pushes its own figure down inside the tile, and the
    // row lifts that tile instead.
    final ta = tester.getRect(find.byType(RawStat).first);
    final tb = tester.getRect(find.byType(RawStat).last);
    expect(ta.top, greaterThan(tb.top));
  });
  testWidgets('footnote and micro chart: the chart is a picture, heard as '
      'its summary; the footnote is read last', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        Center(
          child: RawStat(
            label: 'Signups',
            value: '1,204',
            change: '8%',
            trend: RawStatTrend.up,
            history: const [3, 5, 4, 7, 9],
            historySummary: 'rising for 5 weeks',
            footnote: 'Updated 5 min ago',
            builder: (context, d) => _tile(d),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RawStat)).value,
      '1,204, up 8%, rising for 5 weeks, Updated 5 min ago',
    );
    expect(_last!.history, [3, 5, 4, 7, 9]);
    expect(_last!.footnote, 'Updated 5 min ago');
    handle.dispose();
  });
}
