// RawStat: a figure, its move and its sentiment, said as one sentence.
import 'package:flutter/rendering.dart';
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
    expect(_last!.signedChange, '\u2066+12%\u2069');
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
    expect(d.signedChange, '\u2066−3%\u2069');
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

  testWidgets('right to left (ar), a signed change keeps its sign before its '
      'figures, the words around it right to left', (tester) async {
    // Where each character of the painted line stands.
    Rect at(RenderParagraph p, int i) => p
        .getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1))
        .single
        .toRect();

    for (final (trend, change) in [
      (RawStatTrend.up, '25%'),
      (RawStatTrend.down, '25%'),
      (RawStatTrend.up, '٢٥٪'),
    ]) {
      await tester.pumpWidget(
        harness(
          textDirection: TextDirection.rtl,
          Center(
            child: RawStat(
              label: 'الإيرادات',
              value: '42',
              change: change,
              trend: trend,
              comparison: 'عن الشهر الماضي',
              builder: (context, d) => Text(
                '${d.signedChange} ${d.comparison}',
                key: const ValueKey('change'),
              ),
            ),
          ),
        ),
      );
      final p = tester.renderObject<RenderParagraph>(
        find.byKey(const ValueKey('change')),
      );
      final text = p.text.toPlainText();
      final sign = text.indexOf(RegExp('[+−]'));
      final figures = sign + 1;
      final words = text.indexOf('ع');
      final where = '$trend $change';
      // The sign at the figures' left, as in "+25%".
      expect(
        at(p, sign).right,
        lessThanOrEqualTo(at(p, figures).left + 0.01),
        reason: where,
      );
      // The figures, after the sign, read left to right.
      expect(
        at(p, figures).left,
        lessThan(at(p, figures + 1).left),
        reason: where,
      );
      // The line still reads right to left: the change first, at the right,
      // then the comparison on its left.
      expect(
        at(p, words).right,
        lessThanOrEqualTo(at(p, sign).left + 0.01),
        reason: where,
      );
    }
  });

  testWidgets('a change worded in a right-to-left script starts with its sign, '
      'its words after it on the left', (tester) async {
    Rect at(RenderParagraph p, int i) => p
        .getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1))
        .single
        .toRect();

    for (final (trend, change) in [
      (RawStatTrend.up, '٣ ساعات'),
      (RawStatTrend.down, '٣ ساعات'),
      (RawStatTrend.up, '3 שעות'),
    ]) {
      for (final direction in TextDirection.values) {
        late RawStatDetails details;
        await tester.pumpWidget(
          harness(
            textDirection: direction,
            Center(
              child: RawStat(
                label: 'الساعات',
                value: '42',
                change: change,
                trend: trend,
                builder: (context, d) {
                  details = d;
                  return Text(d.signedChange!, key: const ValueKey('change'));
                },
              ),
            ),
          ),
        );
        final p = tester.renderObject<RenderParagraph>(
          find.byKey(const ValueKey('change')),
        );
        final text = p.text.toPlainText();
        final sign = text.indexOf(RegExp('[+−]'));
        final where = '$trend $change ${direction.name}';
        expect(details.signedChange, contains(change), reason: where);
        // Read from the right: the sign, the figure, then the word.
        expect(
          at(p, sign).left,
          greaterThanOrEqualTo(at(p, sign + 1).right - .01),
          reason: where,
        );
        expect(
          at(p, sign + 1).left,
          greaterThanOrEqualTo(at(p, sign + 3).right - .01),
          reason: where,
        );
      }
    }
  });

  testWidgets('the isolate marks take no room', (tester) async {
    late RawStatDetails details;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawStat(
            label: 'Revenue',
            value: '42',
            change: '12%',
            trend: RawStatTrend.up,
            builder: (context, d) {
              details = d;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(d.signedChange!, key: const ValueKey('signed')),
                  const Text('+12%', key: ValueKey('plain')),
                ],
              );
            },
          ),
        ),
      ),
    );
    expect(details.signedChange, isNot('+12%'));
    expect(
      tester.getSize(find.byKey(const ValueKey('signed'))),
      tester.getSize(find.byKey(const ValueKey('plain'))),
    );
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

  group('RawStatValue fit', () {
    // A single line of the test font: its baseline three quarters down, as
    // drawn (shrunk or not).
    double drawnBaseline(WidgetTester tester, Finder text) {
      final r = tester.getRect(text);
      return r.top + r.height * 0.75;
    }

    // Two tiles side by side, 160 wide each, lined up on their figures; the
    // second figure is far too long for its tile.
    Widget row({double textScale = 1}) => harness(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 320,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              for (final (label, value) in const [
                ('Users', '1,204'),
                ('Revenue', r'$12,400,000'),
              ])
                Expanded(
                  child: RawStat(
                    label: label,
                    value: value,
                    builder: (context, d) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(d.label, style: const TextStyle(fontSize: 12)),
                        RawStatValue(
                          fit: true,
                          child: Text(
                            d.value,
                            style: const TextStyle(fontSize: 40),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      textScale: textScale,
    );

    for (final scale in const [1.0, 2.0]) {
      testWidgets('a figure shrunk to fit its tile keeps the row on the '
          "figures' baseline (text at ${scale * 100}%)", (tester) async {
        await tester.pumpWidget(row(textScale: scale));
        final short = find.text('1,204');
        final long = find.text(r'$12,400,000');
        final drawn = tester.getRect(long);
        // Shrunk into its tile, from the reading start.
        expect(drawn.width, lessThanOrEqualTo(160.01));
        expect(drawn.left, closeTo(160, 0.01));
        expect(drawn.height, lessThan(40 * scale));
        expect(
          drawnBaseline(tester, long),
          closeTo(drawnBaseline(tester, short), 0.01),
        );
      });
    }

    testWidgets('a figure that fits is drawn as it is', (tester) async {
      await tester.pumpWidget(row());
      expect(tester.getSize(find.text('1,204')), const Size(200, 40));
      expect(tester.getRect(find.text('1,204')).left, 0);
    });

    testWidgets('in a wider room the figure sits at the reading start, the '
        'right when right to left', (tester) async {
      for (final (dir, left) in const [
        (TextDirection.ltr, 0.0),
        (TextDirection.rtl, 120.0),
      ]) {
        await tester.pumpWidget(
          harness(
            const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                child: RawStatValue(
                  fit: true,
                  child: Text('42', style: TextStyle(fontSize: 40)),
                ),
              ),
            ),
            textDirection: dir,
          ),
        );
        expect(tester.getRect(find.text('42')).left, left, reason: '$dir');
      }
    });

    testWidgets('a tap lands on the shrunk figure where it is drawn', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        harness(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              child: RawStatValue(
                fit: true,
                child: GestureDetector(
                  onTap: () => taps++,
                  child: const Text(
                    '1234567890',
                    style: TextStyle(fontSize: 40),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final drawn = tester.getRect(find.text('1234567890'));
      expect(drawn.width, closeTo(100, 0.01));
      await tester.tapAt(drawn.center);
      expect(taps, 1);
      await tester.tapAt(drawn.bottomRight + const Offset(0, 20));
      expect(taps, 1);
    });

    testWidgets('dry layout and dry baseline match the layout', (tester) async {
      await tester.pumpWidget(row());
      final box = tester.renderObject<RenderBox>(
        find.byType(RawStatValue).last,
      );
      expect(box.getDryLayout(box.constraints), box.size);
      expect(
        box.getDryBaseline(box.constraints, TextBaseline.alphabetic),
        closeTo(box.size.height * 0.75, 0.01),
      );
    });

    test('debugFillProperties says when it shrinks to fit', () {
      final builder = DiagnosticPropertiesBuilder();
      const RawStatValue(
        fit: true,
        child: Text('42'),
      ).debugFillProperties(builder);
      expect(
        builder.properties.where((p) => p.name == 'fit').single.toString(),
        'shrinks to fit',
      );
    });
  });
}
