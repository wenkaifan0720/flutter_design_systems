// Frosted's meters and cards, one test each at the example's values: the prism
// track and its parts, the legend, bars, meters, the over bar, compare and
// merchant bars, in against out, the split, the statement, the visit strip,
// the due line, balance changes, the route, the done mark; the credit card
// (plain, frozen, on its desktop stage), the debit card, the card number,
// a goal's card and row, the new-goal card, the mosaic and a pane; then
// every one of them at 320 wide and text scale 1.3 in every preset, light
// and dark.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'tiers.dart';

/// Pumps [child] across a phone's page (or a window of [size]), 20 in from
/// each side, under Frosted's host in [preset] and [brightness], at
/// [textScale] and reading [direction]; nothing may throw.
Future<void> _pump(
  WidgetTester t,
  Widget child, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.light,
  String preset = 'opal',
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  bool check = true,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (BuildContext context, Widget? page) => FrostedHost(
        theme: testTheme(preset, Brightness.light),
        darkTheme: testTheme(preset, Brightness.dark),
        brightness: brightness,
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(textDirection: direction, child: page!),
        ),
      ),
      home: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [child],
        ),
      ),
    ),
  );
  if (check) expect(t.takeException(), isNull);
}

/// The node a screen reader lands on for [label].
SemanticsNode _node(WidgetTester t, String label) =>
    t.getSemantics(find.bySemanticsLabel(label));

/// The theme in force at the first [finder] match.
FrostedThemeData _theme(WidgetTester t, Finder finder) =>
    t.element(finder.first).frostedTheme;

/// The width the [Text] at [finder] takes laid out alone, in its style
/// and scale: what it measures when nothing has shortened it.
double _textWidth(WidgetTester t, Finder finder) {
  final element = t.element(finder);
  final text = element.widget as Text;
  final painter = TextPainter(
    text: TextSpan(
      text: text.data,
      style: DefaultTextStyle.of(element).style.merge(text.style),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(element),
  )..layout();
  return painter.width;
}

/// The page's content width: the phone's 390 less the 20 gutters.
const double _w = 350;

const _aKey = ValueKey<String>('band-a');
const _bKey = ValueKey<String>('band-b');

Widget _track({double? pace, String? paceLabel, Widget? scaleStart}) => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedTrack(
      bands: [
        FrostedBand(3, hue: t.hues.cyan, name: 'Everyday', key: _aKey),
        FrostedBand(1, hue: t.hues.seafoam, name: 'Savings', key: _bKey),
      ],
      pace: pace,
      paceLabel: paceLabel,
      scaleStart: scaleStart,
    );
  },
);

Widget _goalsTrack() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FrostedTrack(
          bands: [
            FrostedBand(20860, hue: t.hues.azure, name: 'Emergency fund'),
            FrostedBand(2840, hue: t.hues.sunset, name: 'Lisbon in May'),
            FrostedBand(640, hue: t.hues.lime, name: 'New bike'),
            const FrostedBand(
              5460,
              variant: FrostedBandVariant.left,
              name: 'to go',
            ),
          ],
        ),
        FrostedLegend(
          variant: FrostedLegendVariant.threeColumns,
          children: [
            FrostedLegendEntry(
              'Emergency fund',
              hue: t.hues.azure,
              amount: 20860,
            ),
            FrostedLegendEntry(
              'Lisbon in May',
              hue: t.hues.sunset,
              amount: 2840,
            ),
            FrostedLegendEntry('New bike', hue: t.hues.lime, amount: 640),
          ],
        ),
      ],
    );
  },
);

Widget _allocationLegend() => Builder(
  builder: (context) {
    final h = context.frostedTheme.hues;
    return FrostedLegend(
      variant: FrostedLegendVariant.allocation,
      children: [
        FrostedLegendEntry('Emergency fund', hue: h.azure, amount: 5586.27),
        FrostedLegendEntry('Lisbon in May', hue: h.sunset, amount: 2200),
        FrostedLegendEntry('New bike', hue: h.lime, amount: 640),
      ],
    );
  },
);

Widget _columnsLegend() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    const names = [
      'Rent',
      'Groceries',
      'Dining out',
      'Shopping',
      'Fun',
      'Transport',
      'Health',
      'Subscriptions',
    ];
    return FrostedLegend(
      children: [
        for (var i = 0; i < names.length; i++)
          FrostedLegendEntry(names[i], hue: t.hue(i), amount: 100 + i),
      ],
    );
  },
);

Widget _pane({bool over = false}) => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return SizedBox(
      height: 120,
      child: over
          ? FrostedPane(
              name: const Text('Dining out'),
              hue: t.hues.coral,
              spent: 286.40,
              budget: 250,
              variant: FrostedPaneVariant.featured,
              alert: const Text('Over by \$36.40'),
            )
          : FrostedPane(
              name: const Text('Groceries'),
              hue: t.hues.orchid,
              spent: 412.36,
              budget: 450,
              variant: FrostedPaneVariant.featured,
              meta: const Text('8% less than Sep'),
            ),
    );
  },
);

/// Every component once, for the sweep across presets, sizes and scales.
List<Widget> _everything() => [
  _track(pace: 0.5, paceLabel: 'Budget', scaleStart: const Text('\$0')),
  _goalsTrack(),
  _columnsLegend(),
  Builder(
    builder: (context) => FrostedBar(
      0.63,
      hue: context.frostedTheme.hues.iris,
      variant: FrostedBarVariant.tubeLarge,
      tick: 0.5,
      scaleStart: '63% used',
      scaleEnd: '\$740.18 to go',
    ),
  ),
  Builder(
    builder: (context) =>
        FrostedMeter(0.87, hue: context.frostedTheme.hues.coral, over: true),
  ),
  Builder(
    builder: (context) => FrostedDueLine(
      hue: context.frostedTheme.hues.periwinkle,
      start: const Text('Paid Oct 1'),
      end: const Text('Next due Nov 1'),
    ),
  ),
  const FrostedDoneMark(),
  _pane(over: true),
];

void main() {
  setUp(
    () =>
        TestWidgetsFlutterBinding
            .instance
            .platformDispatcher
            .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
          disableAnimations: true,
        ),
  );
  tearDown(
    () => TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue(),
  );

  group('meters', () {
    testWidgets('FrostedTrack lays its bands across the width by weight, 1 '
        'apart, and sets the pace tick at its fraction', (t) async {
      await _pump(t, _track(pace: 0.5));
      final a = t.getRect(find.byKey(_aKey));
      final b = t.getRect(find.byKey(_bKey));
      expect(a.left, 20);
      expect(a.width, moreOrLessEquals((_w - 1) * 0.75, epsilon: 0.01));
      expect(b.left, moreOrLessEquals(a.right + 1, epsilon: 0.01));
      expect(b.right, moreOrLessEquals(20 + _w, epsilon: 0.01));
      expect(a.height, 40);
      final tick = t.getRect(find.byType(FrostedPaceTick));
      expect(
        tick.center.dx,
        moreOrLessEquals(20 + (_w - 1) * 0.5, epsilon: 0.01),
      );
      expect(tick.top, a.top - 6);
      expect(tick.height, 40 + 12);
      expect(_node(t, 'Everyday 75%, Savings 25%'), isNotNull);
    });

    testWidgets('FrostedTrack counts the gaps before the pace tick and anchors '
        'the pace label 8 before it', (t) async {
      await _pump(
        t,
        _track(
          pace: 0.9,
          paceLabel: 'Budget \$250',
          scaleStart: const Text('\$0'),
        ),
      );
      const tickX = (_w - 1) * 0.9 + 1;
      final tick = t.getRect(find.byType(FrostedPaceTick));
      expect(tick.center.dx, moreOrLessEquals(20 + tickX, epsilon: 0.01));
      final label = t.getRect(find.text('Budget \$250'));
      expect(label.right, moreOrLessEquals(20 + tickX - 8, epsilon: 0.5));
      expect(label.top, greaterThanOrEqualTo(tick.bottom + 10 - 6));
      expect(find.text('\$0'), findsOneWidget);
    });

    testWidgets('FrostedScale sets its ends as captions on the pace label\'s '
        'line; a long start keeps the line a short end leaves it', (t) async {
      // In the test font (a glyph as wide as its size) 228 and 96 of 350:
      // a start longer than half the line still keeps one line.
      await _pump(
        t,
        const FrostedScale(
          start: Text('36% of what came in'),
          trailing: Text('Net +\$4k'),
          paceAt: 200,
          paceLabel: 'Pace',
        ),
      );
      final th = t.element(find.byType(FrostedScale)).frostedTheme;
      final start = find.text('36% of what came in');
      final end = find.text('Net +\$4k');
      for (final f in [start, end]) {
        final style = DefaultTextStyle.of(t.element(f)).style;
        expect(style.fontSize, th.textTheme.labelMedium.fontSize);
        expect(style.color, th.textTheme.labelMedium.color);
      }
      // Both on one line, on the pace label's line, the end at the end.
      expect(t.getSize(start).height, t.getSize(find.text('Pace')).height);
      expect(t.getRect(start).top, t.getRect(find.text('Pace')).top);
      expect(t.getRect(end).right, moreOrLessEquals(370, epsilon: 0.01));
      expect(t.getRect(start).left, 20);
      // Too long for one line, both narrow in proportion to their words.
      await _pump(
        t,
        const FrostedScale(
          start: Text('What came in this month, by everything it went to'),
          trailing: Text('Net of what went out, +\$4,338.88 kept'),
        ),
        size: const Size(320, 640),
      );
      final a = t.getSize(
        find.text('What came in this month, by everything it went to'),
      );
      final b = t.getSize(find.text('Net of what went out, +\$4,338.88 kept'));
      expect(a.width + b.width, lessThanOrEqualTo(280));
      expect(a.width, greaterThan(b.width));
      // A track stands its scale 10 under it, or its own scaleGap.
      for (final gap in const [10.0, 8.0]) {
        await _pump(
          t,
          Builder(
            builder: (context) => FrostedTrack(
              size: FrostedTrackSize.small,
              bands: [FrostedBand(3, hue: context.frostedTheme.hues.coral)],
              scaleStart: const Text('36%'),
              scaleGap: gap,
            ),
          ),
        );
        expect(
          t.getRect(find.byType(FrostedScale)).top -
              t.getRect(find.byType(FrostedTrack)).top,
          16 + gap,
        );
      }
    });

    testWidgets('FrostedTrack reads right to left: the first band at the end', (
      t,
    ) async {
      await _pump(t, _track(), direction: TextDirection.rtl);
      final a = t.getRect(find.byKey(_aKey));
      final b = t.getRect(find.byKey(_bKey));
      expect(a.right, moreOrLessEquals(20 + _w, epsilon: 0.01));
      expect(b.left, 20);
    });

    testWidgets('FrostedTrack at its sizes: 16 small, 10 least, 56 large on '
        'the desktop', (t) async {
      Widget at(FrostedTrackSize size) => Builder(
        builder: (context) => FrostedTrack(
          size: size,
          bands: [
            FrostedBand(1, hue: context.frostedTheme.hues.seafoam, key: _aKey),
          ],
        ),
      );
      await _pump(t, at(FrostedTrackSize.small));
      expect(t.getSize(find.byKey(_aKey)).height, 16);
      await _pump(t, at(FrostedTrackSize.extraSmall));
      expect(t.getSize(find.byKey(_aKey)).height, 10);
      await _pump(t, at(FrostedTrackSize.large), size: const Size(1280, 900));
      expect(t.getSize(find.byKey(_aKey)).height, 56);
    });

    testWidgets('FrostedLegend fills two columns of four top to bottom, three '
        'across between the ends, and rows with their shares', (t) async {
      await _pump(t, _columnsLegend());
      final rent = t.getTopLeft(find.text('Rent'));
      final fun = t.getTopLeft(find.text('Fun'));
      final groceries = t.getTopLeft(find.text('Groceries'));
      expect(fun.dy, rent.dy);
      expect(fun.dx, greaterThan(rent.dx + 100));
      expect(groceries.dx, rent.dx);
      expect(groceries.dy, greaterThan(rent.dy));
      expect(find.textContaining('\$100.00'), findsOneWidget);
      await _pump(t, _goalsTrack());
      expect(t.getTopLeft(find.byType(FrostedSwatch).first).dx, 20);
      expect(
        t.getTopRight(find.textContaining('\$640.00')).dx,
        lessThanOrEqualTo(20 + _w + 0.5),
      );
      expect(_node(t, 'Emergency fund, \$20,860.00'), isNotNull);
      // Where the three fit (the test face is wide: a 600 page), the last
      // ends at the end and the first two keep their own widths.
      await _pump(t, _goalsTrack(), size: const Size(600, 844));
      expect(
        t.getTopLeft(find.text('Emergency fund').last).dy,
        t.getTopLeft(find.text('New bike').last).dy,
      );
      expect(
        t.getTopRight(find.textContaining('\$640.00')).dx,
        moreOrLessEquals(20 + 560, epsilon: 1),
      );
      // Where the three fit, each name is whole at its own width and the
      // gaps between them share the rest (`repeat(3, auto)`, space-between).
      await _pump(t, _goalsTrack(), size: const Size(1280, 900));
      for (final name in ['Emergency fund', 'Lisbon in May', 'New bike']) {
        final finder = find.text(name).last;
        expect(
          t.getSize(finder).width,
          moreOrLessEquals(_textWidth(t, finder), epsilon: 0.5),
          reason: '$name whole',
        );
      }
      expect(
        t.getTopLeft(find.text('Lisbon in May').last).dx -
            t.getTopRight(find.textContaining('\$20,860.00')).dx,
        greaterThan(16),
      );
      expect(
        t.getTopRight(find.textContaining('\$640.00')).dx,
        moreOrLessEquals(20 + 1240, epsilon: 1),
      );
      await _pump(
        t,
        Builder(
          builder: (context) {
            final h = context.frostedTheme.hues;
            return FrostedLegend(
              variant: FrostedLegendVariant.rows,
              children: [
                FrostedLegendEntry(
                  'Stocks',
                  hue: h.turquoise,
                  share: 81,
                  amount: 39432.60,
                ),
                FrostedLegendEntry(
                  'Bonds',
                  hue: h.lavender,
                  share: 15,
                  amount: 7336.10,
                ),
                FrostedLegendEntry(
                  'Cash',
                  hue: h.silver,
                  share: 4,
                  amount: 2152,
                ),
              ],
            );
          },
        ),
      );
      expect(find.text('81%'), findsOneWidget);
      expect(_node(t, 'Stocks, 81%, \$39,432.60'), isNotNull);
      await _pump(t, _allocationLegend());
      expect(
        t.getTopRight(find.textContaining('\$640.00')).dx,
        lessThanOrEqualTo(20 + _w + 0.5),
      );
      await _pump(t, _allocationLegend(), size: const Size(600, 844));
      expect(
        t.getTopLeft(find.text('Emergency fund')).dy,
        t.getTopLeft(find.text('New bike')).dy,
      );
      expect(
        t.getTopRight(find.textContaining('\$640.00')).dx,
        moreOrLessEquals(20 + 560, epsilon: 1),
      );
      await _pump(t, _allocationLegend(), size: const Size(1280, 900));
      final fund = t.getTopLeft(find.text('Emergency fund'));
      final bike = t.getTopLeft(find.text('New bike'));
      expect(bike.dx, fund.dx);
      expect(bike.dy, greaterThan(fund.dy + 40));
      // `.lg { padding: 10px 0 } .lg + .lg { border-top: 1px }`: a row past
      // the first is its rule, 10, its own line and 10.
      final lisbon = find.text('Lisbon in May');
      final line = t
          .getSize(find.ancestor(of: lisbon, matching: find.byType(Row)).first)
          .height;
      expect(
        bike.dy - t.getTopLeft(lisbon).dy,
        moreOrLessEquals(1 + 10 + line + 10, epsilon: 0.01),
      );
      // `.lg { column-gap: 8px }`: the name 8 past its swatch.
      final swatch = t.getRect(find.byType(FrostedSwatch).first);
      expect(fund.dx - swatch.right, moreOrLessEquals(8, epsilon: 0.01));
      expect(
        t.getTopRight(find.textContaining('\$640.00')).dx,
        moreOrLessEquals(20 + 1240, epsilon: 1),
      );
      expect(find.byType(DecoratedBox), findsWidgets);
    });

    testWidgets('FrostedBar fills its share in each style and says it; a tick '
        'stands at its fraction', (t) async {
      Widget bar(FrostedBarVariant style, {double? tick}) => Builder(
        builder: (context) => FrostedBar(
          0.71,
          hue: context.frostedTheme.hues.sunset,
          variant: style,
          tick: tick,
        ),
      );
      Rect fill() => t.getRect(
        find.descendant(
          of: find.byType(FractionallySizedBox),
          matching: find.byType(FrostedGlass),
        ),
      );
      await _pump(t, bar(FrostedBarVariant.tube));
      expect(fill().width, moreOrLessEquals(_w * 0.71, epsilon: 0.01));
      expect(fill().height, 8);
      expect(fill().left, 20);
      expect(_node(t, '71%'), isNotNull);
      await _pump(t, bar(FrostedBarVariant.thin));
      expect(fill().height, 4);
      await _pump(t, bar(FrostedBarVariant.bar));
      expect(fill().height, 6);
      await _pump(t, bar(FrostedBarVariant.tubeLarge, tick: 0.63));
      expect(fill().height, 12);
      final tick = t.getRect(find.byType(FrostedPaceTick));
      expect(tick.center.dx, moreOrLessEquals(20 + _w * 0.63, epsilon: 0.01));
      expect(tick.height, 20);
    });

    testWidgets('FrostedBar under a scale names its ends and dims when off', (
      t,
    ) async {
      await _pump(
        t,
        Builder(
          builder: (context) => FrostedBar(
            0.63,
            hue: context.frostedTheme.hues.iris,
            variant: FrostedBarVariant.tubeLarge,
            scaleStart: '63% used',
            scaleEnd: '\$740.18 to go',
            dimmed: true,
          ),
        ),
      );
      expect(t.getTopLeft(find.text('63% used')).dx, 20);
      expect(
        t.getTopRight(find.text('\$740.18 to go')).dx,
        moreOrLessEquals(20 + _w, epsilon: 0.5),
      );
      expect(t.widget<Opacity>(find.byType(Opacity)).opacity, 0.45);
    });

    testWidgets('FrostedMeter fills its share on a white track; over, the '
        'budget in the hue and the rest in the over red; small is 3', (
      t,
    ) async {
      Widget meter({bool over = false, bool small = false}) => Builder(
        builder: (context) => FrostedMeter(
          0.9,
          hue: context.frostedTheme.hues.orchid,
          over: over,
          size: small ? FrostedMeterSize.small : FrostedMeterSize.regular,
        ),
      );
      await _pump(t, meter());
      expect(t.getSize(find.byType(FrostedMeter)).height, 4);
      final fill = t.getRect(
        find.descendant(
          of: find.byType(FractionallySizedBox),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(fill.width, moreOrLessEquals(_w * 0.9, epsilon: 0.01));
      expect(_node(t, '90%'), isNotNull);
      await _pump(t, meter(over: true));
      final theme = _theme(t, find.byType(FrostedMeter));
      final boxes = t.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(FrostedMeter),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        boxes.any(
          (b) =>
              (b.decoration as BoxDecoration).color == theme.colorScheme.over,
        ),
        isTrue,
      );
      expect(_node(t, 'Over budget'), isNotNull);
      await _pump(t, meter(small: true));
      expect(t.getSize(find.byType(FrostedMeter)).height, 3);
    });

    testWidgets(
      'FrostedDueLine runs between its two dots and names both ends',
      (t) async {
        await _pump(
          t,
          Builder(
            builder: (context) => FrostedDueLine(
              hue: context.frostedTheme.hues.periwinkle,
              start: const Text('Paid Oct 1'),
              end: const Text('Next due Nov 1'),
            ),
          ),
        );
        expect(t.getTopLeft(find.text('Paid Oct 1')).dx, 20);
        expect(
          t.getTopRight(find.text('Next due Nov 1')).dx,
          moreOrLessEquals(20 + _w, epsilon: 0.5),
        );
        expect(_node(t, 'Paid Oct 1, Next due Nov 1'), isNotNull);
      },
    );

    testWidgets('FrostedDoneMark draws its rings round the check, 200 across '
        'and pulled 16 into its neighbours', (t) async {
      await _pump(t, const FrostedDoneMark());
      expect(t.getSize(find.byType(FrostedDoneMark)).height, 200 - 16);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
      final check = t.getRect(find.byIcon(LucideIcons.check));
      expect(check.center.dx, moreOrLessEquals(20 + _w / 2, epsilon: 0.5));
      expect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter != null),
        paints
          ..circle()
          ..circle()
          ..circle()
          ..circle()
          ..circle(),
      );
      expect(_node(t, 'Done'), isSemantics(isImage: true));
    });
  });

  group('card', () {
    testWidgets('FrostedPane says its name, figure and share, its note under '
        'its meter; over its budget its alert stands in bold under an over '
        'meter; its head keeps the name and the share whole', (t) async {
      await _pump(t, _pane());
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('92% of \$450'), findsOneWidget);
      expect(find.text('8% less than Sep'), findsOneWidget);
      expect(
        t.getTopLeft(find.text('8% less than Sep')).dy,
        moreOrLessEquals(
          t.getBottomLeft(find.byType(FrostedMeter)).dy + 8,
          epsilon: 0.01,
        ),
      );
      expect(find.textContaining('412'), findsOneWidget);
      expect(t.widget<FrostedMeter>(find.byType(FrostedMeter)).over, isFalse);
      await _pump(t, _pane(over: true));
      expect(find.text('Over by \$36.40'), findsOneWidget);
      expect(
        t.widget<Text>(find.text('Over by \$36.40')).style!.fontWeight,
        FontWeight.w600,
      );
      final meter = t.widget<FrostedMeter>(find.byType(FrostedMeter));
      expect(meter.over, isTrue);
      expect(meter.fraction, moreOrLessEquals(250 / 286.40));
      expect(
        _node(t, 'Dining out, \$286.40, 115% of \$250, Over by \$36.40'),
        isNotNull,
      );
      // In a pane too narrow for both, neither word shrinks: the share runs
      // past the end under the clip (`white-space: nowrap; overflow: hidden`).
      await _pump(
        t,
        Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: 160, child: _pane()),
        ),
      );
      final name = find.text('Groceries');
      final share = find.text('92% of \$450');
      expect(
        t.getSize(name).width,
        moreOrLessEquals(_textWidth(t, name), epsilon: 0.5),
      );
      expect(
        t.getSize(share).width,
        moreOrLessEquals(_textWidth(t, share), epsilon: 0.5),
      );
      expect(
        t.getTopLeft(share).dx - t.getTopRight(name).dx,
        greaterThanOrEqualTo(8 - 0.01),
      );
    });
  });

  // The everyday tier: the first preset by day and the second by night.
  group('sweep', () {
    for (final (p, preset) in [for (final p in testPalettes) p.id].indexed) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'every meter and card at 320 wide and text scale 1.3, $preset '
          '${brightness.name}',
          (t) async {
            final failures = <String>[];
            final all = _everything();
            for (var i = 0; i < all.length; i++) {
              await _pump(
                t,
                all[i],
                size: const Size(320, 1400),
                brightness: brightness,
                preset: preset,
                textScale: 1.3,
                check: false,
              );
              final error = t.takeException();
              if (error != null) {
                failures.add('#$i ${all[i].runtimeType}: $error');
              }
            }
            expect(failures, isEmpty);
          },
          tags: sweepUnless(
            (p, brightness) == (0, Brightness.light) ||
                (p, brightness) == (1, Brightness.dark),
          ),
        );
      }
    }
  });
}
