// Each of Ledger's marks on the parts that draw them, by day and by
// lamplight: the options sheet (goldens/options). The book as it ships is
// the first, so each option reads against it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

import 'support/plain_page.dart';

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : ledgerFontFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens/options').existsSync();

typedef _Option = ({String id, LedgerMarks Function(LedgerMarks m) apply});

final List<_Option> _options = [
  (id: 'default', apply: (m) => m),
  (id: 'leader_dashes', apply: (m) => m.copyWith(leader: LedgerLeader.dashes)),
  (id: 'leader_rule', apply: (m) => m.copyWith(leader: LedgerLeader.rule)),
  (id: 'leader_none', apply: (m) => m.copyWith(leader: LedgerLeader.none)),
  (
    id: 'rules_single',
    apply: (m) =>
        m.copyWith(rules: const LedgerRules(totals: LedgerTotalRule.single)),
  ),
  (
    id: 'rules_none',
    apply: (m) =>
        m.copyWith(rules: const LedgerRules(totals: LedgerTotalRule.none)),
  ),
  (
    id: 'rules_underlined',
    apply: (m) => m.copyWith(rules: const LedgerRules(underlineTotals: true)),
  ),
  (
    id: 'rules_margin',
    apply: (m) => m.copyWith(rules: const LedgerRules(margin: true)),
  ),
  for (final grain in [
    LedgerPaperGrain.laid,
    LedgerPaperGrain.feint,
    LedgerPaperGrain.quadrille,
  ])
    (
      id: 'paper_${grain.name}',
      apply: (m) => m.copyWith(paper: m.paper.copyWith(grain: grain)),
    ),
  for (final form in [LedgerGuillocheForm.wave, LedgerGuillocheForm.lathe])
    (
      id: 'guilloche_${form.name}',
      apply: (m) => m.copyWith(paper: m.paper.copyWith(guilloche: form)),
    ),
  (
    id: 'watermark_off',
    apply: (m) => m.copyWith(paper: m.paper.copyWith(watermark: false)),
  ),
  for (final shape in [
    LedgerStampShape.oval,
    LedgerStampShape.box,
    LedgerStampShape.rosette,
  ])
    (
      id: 'stamp_${shape.name}',
      apply: (m) => m.copyWith(stamp: LedgerStamp(shape: shape)),
    ),
  (
    id: 'stamp_worn',
    apply: (m) => m.copyWith(stamp: const LedgerStamp(wear: .6)),
  ),
  (
    id: 'stamp_square_inked',
    apply: (m) =>
        m.copyWith(stamp: const LedgerStamp(color: Color(0xFF4A6FB5), tilt: 0)),
  ),
  for (final edge in [
    LedgerSlipEdge.torn,
    LedgerSlipEdge.pinked,
    LedgerSlipEdge.deckle,
    LedgerSlipEdge.straight,
  ])
    (id: 'edge_${edge.name}', apply: (m) => m.copyWith(slipEdge: edge)),
];

class _Panel extends StatelessWidget {
  const _Panel();

  @override
  Widget build(BuildContext context) => const LedgerScreen(
    backdrop: LedgerWatermark(),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LedgerReceipt(
          kind: Text('Wren · Transaction'),
          number: Text('No. T280812BLUE'),
          leading: LedgerMonogram(
            'Blue Fern Café',
            size: LedgerMonogramSize.record,
          ),
          name: Text('Blue Fern Café'),
          subtitle: Text('Dining out · Wren Card ··7730'),
          figure: LedgerFigure(-6.75),
          seal: LedgerSeal(
            kicker: Text('Wren Card'),
            value: Text('Paid'),
            foot: Text('Oct 28'),
          ),
          details: [
            LedgerKeyValue(Text('Status'), Text('Posted')),
            LedgerKeyValue(Text('Card'), Text('··7730')),
          ],
        ),
        SizedBox(height: 24),
        LedgerStatementTotal(title: Text('New balance'), amount: 2480.12),
        SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            LedgerSeal(
              kicker: Text('Budget'),
              value: Text('Over'),
              foot: Text('+\$36.40'),
              tone: LedgerSealTone.over,
              size: LedgerSealSize.memo,
            ),
            LedgerGuilloche(size: 120),
          ],
        ),
      ],
    ),
  );
}

void main() {
  test('Ledger\'s own marks are the bank book, and each option keeps its '
      'value through copyWith and lerp', () {
    expect(LedgerThemeData.light().marks, LedgerMarks.bankBook);
    for (final option in _options) {
      final marks = option.apply(LedgerMarks.bankBook);
      final theme = LedgerThemeData.light().copyWith(marks: marks);
      expect(theme.marks, marks, reason: option.id);
      expect(
        LedgerThemeData.lerp(LedgerThemeData.light(), theme, 1).marks,
        marks,
        reason: option.id,
      );
      expect(theme.copyWith(), theme, reason: option.id);
    }
  });

  group('options', () {
    setUpAll(_loadFonts);
    for (final option in _options) {
      for (final brightness in Brightness.values) {
        final name = '${option.id}_${brightness.name}';
        testWidgets(
          '${option.id} by ${brightness.name} matches its golden',
          (t) async {
            t.view.physicalSize = const Size(420 * 2, 900 * 2);
            t.view.devicePixelRatio = 2;
            addTearDown(t.view.reset);
            final base = brightness == Brightness.dark
                ? LedgerThemeData.dark()
                : LedgerThemeData.light();
            final theme = base.copyWith(marks: option.apply(base.marks));
            await t.pumpWidget(
              WidgetsApp(
                color: const Color(0xFF000000),
                pageRouteBuilder: ledgerPages,
                debugShowCheckedModeBanner: false,
                builder: (context, child) => LedgerHost(
                  currency: 'USD',
                  theme: theme,
                  darkTheme: theme,
                  brightness: brightness,
                  child: child!,
                ),
                home: const _Panel(),
              ),
            );
            await t.pump();
            await t.pump(const Duration(seconds: 1));
            expect(t.takeException(), isNull);
            await expectLater(
              // The whole view, at its device pixels (2x).
              find.byType(WidgetsApp),
              matchesGoldenFile('goldens/options/$name.png'),
            );
          },
          skip: !_recorded,
          tags: 'goldens',
        );
      }
    }
  });
}
