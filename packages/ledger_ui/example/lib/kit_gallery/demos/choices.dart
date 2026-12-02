/// Choosing and listing: the menu of months Spending can show
/// ([LedgerMenu]), the budget sheet's suggestion ([LedgerSuggestion]),
/// the categories as tiles, options and a margin's mini line
/// ([LedgerCategoryTile], [LedgerOption], [LedgerCategoryMini]), a goal's
/// icon ([LedgerIconPicker]), Move's four ways ([LedgerWays]), an
/// allocation's kinds and a portfolio's funds ([LedgerAllocationRow],
/// [LedgerHoldings]), two acts side by side ([LedgerButtonRow]) and the
/// account holder's certificate ([LedgerMemberCard]). Every word is the
/// sample bank's (wren.dart, else the source line named beside it).
library;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit_format.dart';
import '../kit.dart';

Widget kitChoicesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Choices & the member card',
  sections: [
    kitSection('Menu', children: [kitSpecimenMenu()]),
    kitSection(
      'Suggestion',
      children: [kitSpan(KitSpan.half, kitSpecimenSuggestion())],
    ),
    kitSection(
      'Category options',
      children: [kitSpan(KitSpan.half, kitSpecimenCategoryOptions())],
    ),
    kitSection(
      'Icon picker',
      children: [kitSpan(KitSpan.half, kitSpecimenIconPicker())],
    ),
    kitSection(
      'Ways to move money',
      children: [kitSpan(KitSpan.full, kitSpecimenWays())],
    ),
    kitSection(
      'Allocation',
      children: [kitSpan(KitSpan.margin, kitSpecimenAllocation())],
    ),
    kitSection(
      'Two acts',
      children: [kitSpan(KitSpan.main, kitSpecimenButtonRow())],
    ),
  ],
);

// Values the gallery's wren.dart does not bind, taken from the source.

/// with the sample data
const String _suggestWhy =
    'Your September and October average, rounded up to \$5.';

/// the new goal's icons, in order.
const List<LedgerIconChoice> _goalIcons = [
  LedgerIconChoice(LucideIcons.plane, 'plane'),
  LedgerIconChoice(LucideIcons.shield, 'shield'),
  LedgerIconChoice(LucideIcons.bike, 'bike'),
  LedgerIconChoice(LucideIcons.house, 'house'),
  LedgerIconChoice(LucideIcons.car, 'car'),
  LedgerIconChoice(LucideIcons.gift, 'gift'),
  LedgerIconChoice(LucideIcons.graduationCap, 'graduation-cap'),
  LedgerIconChoice(LucideIcons.heart, 'heart'),
  LedgerIconChoice(LucideIcons.umbrella, 'umbrella'),
  LedgerIconChoice(LucideIcons.piggyBank, 'piggy-bank'),
];

// Each holding: name, symbol, kind, shares ("N shares", else "Settled
// cash"), value, today.

LedgerStackTone _tone(String hatch) => switch (hatch) {
  'green' => LedgerStackTone.accent,
  'pale' => LedgerStackTone.pale,
  _ => LedgerStackTone.ink,
};

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// Spending's months, newest first, October checked.
Widget kitSpecimenMenu() => Align(
  alignment: AlignmentDirectional.centerStart,
  child: LedgerMenu<String>(
    head: Text('Spent by month'),
    semanticLabel: 'Months',
    value: kitSpentByMonth.first.$1,
    onChanged: (_) {},
    items: [
      for (final m in kitSpentByMonth)
        LedgerMenuItem(value: m.$1, label: m.$1, amount: m.$2),
    ],
  ),
);

/// The budget sheet's suggestion for Dining out: $275.
Widget kitSpecimenSuggestion() => LedgerSuggestion(
  amount: kitDiningSuggested,
  text: Text(_suggestWhy),
  onTap: () {},
);

/// The category sheet of the Blue Fern Café purchase: Dining out chosen.
Widget kitSpecimenCategoryOptions() => LedgerRows(
  children: [
    for (final c in kitCategories)
      LedgerOption(
        icon: Icon(c.icon),
        label: Text(c.name),
        selected: c.name == kitBlueFernCategory,
        onTap: () {},
      ),
  ],
);

/// The new goal's ten icons, the plane chosen; a press or the keys choose
/// another.
Widget kitSpecimenIconPicker() {
  var chosen = _goalIcons.first.icon;
  return StatefulBuilder(
    builder: (context, setState) => LedgerIconPicker(
      choices: _goalIcons,
      value: chosen,
      onChanged: (glyph) => setState(() => chosen = glyph),
    ),
  );
}

/// Move's four ways: six bills due in November, Lisbon
/// behind.
Widget kitSpecimenWays() {
  final behind = kitGoals.firstWhere((g) => g.behind);
  return LedgerWays(
    ways: [
      for (final (i, a) in kitActs.indexed)
        LedgerWay(
          icon: Icon(a.$1),
          title: a.$2,
          text: switch (i) {
            0 => 'Between your accounts',
            // word(len(nov), True): the six bills in kitBills.
            1 => 'Six due in ${KitFormat.month(kitBills.first.due)}',
            2 => '${behind.name.split(' ').first} is behind',
            _ => 'Share a purchase',
          },
          onTap: () {},
        ),
    ],
  );
}

/// Investing's allocation: the hatched bar over its three kinds.
Widget kitSpecimenAllocation() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: LedgerSpacing.s8,
  children: [
    LedgerStackBar(
      parts: [
        for (final a in kitAllocation) LedgerStackPart(a.$2, _tone(a.$3)),
      ],
    ),
    LedgerRows(
      children: [
        for (final a in kitAllocation)
          LedgerAllocationRow(
            tone: _tone(a.$3),
            name: Text(a.$1),
            amount: a.$2,
            share: Text(a.$4),
          ),
      ],
    ),
  ],
);

/// The sent transfer's two acts.
Widget kitSpecimenButtonRow() => LedgerButtonRow(
  children: [
    LedgerButton.filled(
      Text('Back to Home'),
      icon: const Icon(LucideIcons.house),
      expand: true,
      onPressed: () {},
    ),
    LedgerButton(
      Text('View transfer'),
      icon: const Icon(LucideIcons.receipt),
      expand: true,
      onPressed: () {},
    ),
  ],
);
