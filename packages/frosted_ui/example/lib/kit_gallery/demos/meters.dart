/// The meters: the [FrostedTrack] of bands at its three sizes with its
/// labels, pace tick, scale and [FrostedLegend]; [FrostedBar] in its four
/// styles; [FrostedMeter] plain, over and small; [FrostedBudgetBar];
/// [FrostedCompareBars]; [FrostedMerchantBars]; [FrostedInOut]; [FrostedSplitBar];
/// [FrostedStatementTimeline]; [FrostedVisitStrip]; [FrostedDueLine];
/// [FrostedBalanceChanges]; [FrostedRoute]; and [FrostedDoneMark].
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitMetersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Meters',
  sections: [
    kitSection(
      'The prism track',
      children: [
        kitSpecimenTrackGoals(),
        kitSpecimenLegendAllocation(),
        kitSpecimenTrackPace(),
        kitSpecimenTrackAllocation(),
        kitSpecimenTrackSpending(),
      ],
    ),
    kitSection(
      "A move's tracks: leaving Everyday, arriving in Savings",
      children: [kitSpecimenTrackMove()],
    ),
    kitSection(
      'Bars',
      children: [
        kitSpecimenBar(),
        kitSpecimenBarThin(),
        kitSpecimenTube(),
        kitSpecimenTubeLarge(),
      ],
    ),
    kitSection(
      'Meters',
      children: [
        kitSpecimenMeter(),
        kitSpecimenMeterOver(),
        kitSpecimenMeterSmall(),
      ],
    ),
    kitSection('Done', children: [kitSpecimenDoneMark()]),
  ],
);

/// The goals' large track: three goals and what is left, the three-across
/// legend under it.
Widget kitSpecimenTrackGoals() => Builder(
  builder: (context) {
    final h = context.frostedTheme.hues;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FrostedTrack(
          bands: [
            FrostedBand(20860, hue: h.azure, name: 'Emergency fund'),
            FrostedBand(2840, hue: h.sunset, name: 'Lisbon in May'),
            FrostedBand(640, hue: h.lime, name: 'New bike'),
            FrostedBand(5460, variant: FrostedBandVariant.left, name: 'to go'),
          ],
        ),
        FrostedLegend(
          variant: FrostedLegendVariant.threeColumns,
          children: [
            FrostedLegendEntry('Emergency fund', hue: h.azure, amount: 20860),
            FrostedLegendEntry('Lisbon in May', hue: h.sunset, amount: 2840),
            FrostedLegendEntry('New bike', hue: h.lime, amount: 640),
          ],
        ),
      ],
    );
  },
);

/// Where the year's saving went: the three goals on the large track, the
/// legend three across on a phone and, beside the chart on the desktop,
/// rows with hairlines between.
Widget kitSpecimenLegendAllocation() => Builder(
  builder: (context) {
    final h = context.frostedTheme.hues;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FrostedTrack(
          bands: [
            FrostedBand(5586.27, hue: h.azure, name: 'Emergency fund'),
            FrostedBand(2200, hue: h.sunset, name: 'Lisbon in May'),
            FrostedBand(640, hue: h.lime, name: 'New bike'),
          ],
        ),
        FrostedLegend(
          variant: FrostedLegendVariant.allocation,
          children: [
            FrostedLegendEntry('Emergency fund', hue: h.azure, amount: 5586.27),
            FrostedLegendEntry('Lisbon in May', hue: h.sunset, amount: 2200),
            FrostedLegendEntry('New bike', hue: h.lime, amount: 640),
          ],
        ),
      ],
    );
  },
);

/// A record's merchant in its category's September: the small track with
/// the rest as a part band, the budget's pace tick and label, and the two
/// parts under it.
Widget kitSpecimenTrackPace() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    final hue = t.hues.coral;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FrostedTrack(
          size: FrostedTrackSize.small,
          bands: [
            FrostedBand(38.40, hue: hue, name: 'Mesa Taqueria'),
            FrostedBand(
              224.70,
              hue: hue,
              variant: FrostedBandVariant.part,
              name: 'The rest of September',
            ),
          ],
          pace: 250 / 263.10,
          paceLabel: 'Budget \$250',
          // The caption stands on the page, in the page's ink.
          scaleStart: Text(
            '\$0',
            style: FrostedTheme.pageOf(context).textTheme.labelMedium,
          ),
        ),
        FrostedLegend(
          variant: FrostedLegendVariant.rows,
          children: [
            FrostedLegendEntry(
              'Mesa Taqueria',
              hue: hue,
              amount: 38.40,
              current: true,
            ),
            FrostedLegendEntry(
              'The rest of September',
              hue: hue,
              amount: 224.70,
              part: true,
            ),
          ],
        ),
      ],
    );
  },
);

/// Investing by kind: the small track and its rows with their shares.
Widget kitSpecimenTrackAllocation() => Builder(
  builder: (context) {
    final h = context.frostedTheme.hues;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FrostedTrack(
          size: FrostedTrackSize.small,
          bands: [
            FrostedBand(39432.60, hue: h.turquoise, name: 'Stocks'),
            FrostedBand(7336.10, hue: h.lavender, name: 'Bonds'),
            FrostedBand(2152, hue: h.silver, name: 'Cash'),
          ],
        ),
        FrostedLegend(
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
            FrostedLegendEntry('Cash', hue: h.silver, share: 4, amount: 2152),
          ],
        ),
      ],
    );
  },
);

/// Where October went: the eight categories on the large track and the
/// two-column legend under it.
Widget kitSpecimenTrackSpending() => Builder(
  builder: (context) {
    final h = context.frostedTheme.hues;
    const names = [
      'Rent & home',
      'Groceries',
      'Dining out',
      'Shopping',
      'Fun',
      'Transport',
      'Health',
      'Subscriptions',
    ];
    const amounts = [
      1150.0,
      412.36,
      286.40,
      214.75,
      143.45,
      118.20,
      96.0,
      64.96,
    ];
    final hues = h.categories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        FrostedTrack(
          bands: [
            for (var i = 0; i < names.length; i++)
              FrostedBand(amounts[i], hue: hues[i], name: names[i]),
          ],
        ),
        FrostedLegend(
          children: [
            for (var i = 0; i < names.length; i++)
              FrostedLegendEntry(names[i], hue: hues[i], amount: amounts[i]),
          ],
        ),
      ],
    );
  },
);

/// The least tracks of a move: \$500 leaving Everyday, \$500 arriving in
/// Savings.
Widget kitSpecimenTrackMove() => Builder(
  builder: (context) {
    final h = context.frostedTheme.hues;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FrostedTrack(
          size: FrostedTrackSize.extraSmall,
          bands: [
            FrostedBand(5748.30, hue: h.cyan, name: 'Everyday'),
            FrostedBand(
              500,
              hue: h.cyan,
              variant: FrostedBandVariant.leave,
              name: 'leaving',
            ),
          ],
        ),
        FrostedTrack(
          size: FrostedTrackSize.extraSmall,
          bands: [
            FrostedBand(21500, hue: h.seafoam, name: 'Savings'),
            FrostedBand(
              500,
              hue: h.seafoam,
              variant: FrostedBandVariant.arrive,
              name: 'arriving',
            ),
          ],
        ),
      ],
    );
  },
);

/// A merchant's share as the 6 bar.
Widget kitSpecimenBar() => Builder(
  builder: (context) => FrostedBar(
    0.7773,
    hue: context.frostedTheme.hues.coral,
    variant: FrostedBarVariant.bar,
  ),
);

/// The thin bar under a merchant row.
Widget kitSpecimenBarThin() => Builder(
  builder: (context) => FrostedBar(
    0.6819,
    hue: context.frostedTheme.hues.coral,
    variant: FrostedBarVariant.thin,
  ),
);

/// A goal's tube, 71% saved.
Widget kitSpecimenTube() => Builder(
  builder: (context) => FrostedBar(0.71, hue: context.frostedTheme.hues.sunset),
);

/// The card's limit as the large tube with the autopay tick and its scale.
Widget kitSpecimenTubeLarge() => Builder(
  builder: (context) => FrostedBar(
    0.6299,
    hue: context.frostedTheme.hues.iris,
    variant: FrostedBarVariant.tubeLarge,
    tick: 0.5,
    scaleStart: '63% used',
    scaleEnd: '\$740.18 to go',
  ),
);

/// A pane's meter, 92% of its budget.
Widget kitSpecimenMeter() => Builder(
  builder: (context) =>
      FrostedMeter(0.9164, hue: context.frostedTheme.hues.orchid),
);

/// A pane over its budget: the budget in the hue, the rest in red.
Widget kitSpecimenMeterOver() => Builder(
  builder: (context) => FrostedMeter(
    250 / 286.40,
    hue: context.frostedTheme.hues.coral,
    over: true,
  ),
);

/// A small pane's 3 meter.
Widget kitSpecimenMeterSmall() => Builder(
  builder: (context) => FrostedMeter(
    0.74,
    hue: context.frostedTheme.hues.mint,
    size: FrostedMeterSize.small,
  ),
);

/// A transfer sent: the check in its rings.
Widget kitSpecimenDoneMark() => const FrostedDoneMark();
