/// The list section, a titled section of rows of one kind: in its tile
/// under a head saying how many, with an act at the head's end, or on the
/// canvas under a section head on a phone.
library;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitListSectionDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'List section',
  sections: [
    kitSection(
      'Transactions in their tile',
      children: [kitSpecimenListSection()],
    ),
    kitSection(
      'With See all at the head\'s end',
      children: [kitSpecimenListSectionAction()],
    ),
    kitSection(
      'On the canvas under a section head (the desktop heads its tile)',
      children: [kitSpecimenListSectionCanvas()],
    ),
  ],
);

List<Widget> _recent(BuildContext context) {
  final t = context.frostedTheme;
  return [
    // The day's net is its rows' sum.
    // The package's gallery shows the day as list tiles: the transaction row is
    // a banking app's part, built on the parts library.
    FrostedListTile(
      leading: FrostedIconMark(Icon(LucideIcons.coffee), hue: t.hues.coral),
      title: Text('Blue Fern Café'),
      meta: Text('Dining out · 8:12 AM'),
      trailing: const FrostedAmount(-6.75),
      onPressed: () {},
    ),
    FrostedListTile(
      leading: FrostedIconMark(Icon(LucideIcons.busFront), hue: t.hues.mint),
      title: Text('Harbor Transit'),
      meta: Text('Transport · 7:48 AM'),
      trailing: const FrostedAmount(-2.90),
      onPressed: () {},
    ),
    FrostedListTile(
      leading: FrostedIconMark(Icon(LucideIcons.banknote), hue: t.hues.seafoam),
      title: Text('Northwind Studio'),
      meta: Text('Paycheck · 6:31 AM'),
      trailing: const FrostedAmount(3412.50),
      onPressed: () {},
    ),
  ];
}

// --- catalog specimens -------------------------------------------------------

/// Everyday's transactions in their tile, 32 in October at the head's end.
Widget kitSpecimenListSection() => Builder(
  builder: (context) => FrostedListSection(
    title: Text('Transactions'),
    aside: Text('32 in October'),
    rows: _recent(context),
  ),
);

/// Home's recent activity with See all at the head's end.
Widget kitSpecimenListSectionAction() => Builder(
  builder: (context) => FrostedListSection(
    title: Text('Recent'),
    trailing: FrostedButton.glass(
      size: FrostedButtonSize.small,
      onPressed: () {},
      child: Text('See all'),
    ),
    rows: _recent(context).take(3).toList(),
  ),
);

/// Home's accounts under a section head on the canvas (the desktop heads
/// the tile instead).
Widget kitSpecimenListSectionCanvas() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedListSection(
      title: Text('Accounts'),
      aside: Text('3 accounts'),
      tile: false,
      rows: [
        FrostedListTile(
          leading: FrostedIconMark(Icon(LucideIcons.wallet), hue: t.hues.cyan),
          title: Text('Everyday'),
          meta: Text('Checking ·· 4821'),
          trailing: const FrostedAmount(6248.30, signed: false),
          onPressed: () {},
        ),
        FrostedListTile(
          leading: FrostedIconMark(
            Icon(LucideIcons.piggyBank),
            hue: t.hues.seafoam,
          ),
          title: Text('Savings'),
          meta: Text('4.10% APY ·· 9015'),
          trailing: const FrostedAmount(21500, signed: false),
          onPressed: () {},
        ),
        FrostedListTile(
          leading: FrostedIconMark(Icon(LucideIcons.plane), hue: t.hues.sunset),
          title: Text('Lisbon fund'),
          meta: Text('Goal pot'),
          trailing: const FrostedAmount(2840, signed: false),
          onPressed: () {},
        ),
      ],
    );
  },
);
