/// The register: the transactions as a statement ([LedgerRegister]), in
/// day groups ([LedgerDayGroup]: the day, its date for Today and
/// Yesterday, its net) of rows ([LedgerTransactionRow]: the merchant's
/// monogram, a pending one tagged, its category and time under it, its
/// signed amount), in columns under their heads from 1024 wide; Home's
/// recent activity, each row carrying its day; and the month's bills
/// ([LedgerBillList] of [LedgerBillRow]: the date tab, the payee on its
/// leader, the account and the status, the amount). Every row is the
/// sample bank's (wren.dart).
library;

import 'package:ledger_ui/ledger_ui.dart';

import '../kit.dart';

Widget kitRegisterDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Register',
  sections: [
    kitSection(
      "Activity's days",
      children: [kitSpan(KitSpan.full, kitSpecimenRegister())],
    ),
    kitSection(
      'One account (Everyday)',
      children: [
        kitSpan(
          KitSpan.full,
          LedgerRegister(
            columns: LedgerRegisterColumns.oneAccount,
            heads: const ['Time', 'Merchant', 'Category', 'Amount'],
            children: [for (final d in kitEverydayDays) _day(d)],
          ),
        ),
      ],
    ),
    kitSection(
      'Recent activity, day and time',
      children: [kitSpan(KitSpan.full, kitSpecimenRecent())],
    ),
    kitSection(
      'A month rule',
      children: [
        kitSpan(
          KitSpan.full,
          LedgerRegister(
            children: [
              _day(kitDays.last),
              LedgerMonthRule(
                Text(kitSpentByMonth[1].$1),
                note: Text('Last month'),
              ),
            ],
          ),
        ),
      ],
    ),
  ],
);

LedgerTransactionRow _row(KitTx t, {bool withDay = false}) =>
    LedgerTransactionRow(
      title: Text(t.title),
      category: Text(t.subtitle),
      when: Text(withDay ? '${t.day}, ${t.time}' : t.time),
      account: Text(t.account),
      amount: t.amount,
      initials: t.lead,
      glyph: switch (t.icon) {
        final glyph? => Icon(glyph),
        null => null,
      },
      pending: t.pending,
      onTap: () {},
    );

LedgerDayGroup _day(KitDay d) => LedgerDayGroup(
  Text(d.label),
  note: switch (d.note) {
    final words? => Text(words),
    null => null,
  },
  net: d.net,
  rows: [for (final t in d.rows) _row(t)],
);

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// Activity's first two days, under the desktop's column heads.
Widget kitSpecimenRegister() => LedgerRegister(
  heads: const ['Time', 'Merchant', 'Category', 'Account', 'Amount'],
  children: [for (final d in kitDays.take(2)) _day(d)],
);

/// A purchase not yet posted: Blue Fern Café this morning.
Widget kitSpecimenTransactionRow() => LedgerRegister(
  children: [
    LedgerDayGroup(
      Text(kitDays.first.label),
      note: switch (kitDays.first.note) {
        final words? => Text(words),
        null => null,
      },
      net: kitDays.first.net,
      rows: <LedgerTransactionRow>[_row(kitBlueFern)],
    ),
  ],
);

/// Home's recent activity: each row its day and time, no day groups.
Widget kitSpecimenRecent() => LedgerRegister(
  showDay: true,
  children: <LedgerTransactionRow>[
    for (final t in kitRecent) _row(t, withDay: true),
  ],
);
