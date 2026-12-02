/// The slips and memos the pages print on the light paper beyond the
/// receipt and the cheque: the card's statement ([LedgerStatementSlip]),
/// the spending memo ([LedgerMemo]) and a goal's memo slip
/// ([LedgerMemoSlip]), the frozen card's notice ([LedgerFrozenBanner]), the
/// transfer's done head ([LedgerDoneHead]), the split ticket
/// ([LedgerSplitTicket]), what a goal holds after the money lands
/// ([LedgerSavedAfter]) and the row summing the contributions before
/// ([LedgerBeforeRow]). Every word and figure is the sample bank's (wren.dart,
/// else the source page named beside it).
library;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit_format.dart';
import '../kit.dart';

Widget kitSlipsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Slips & memos',
  sections: [
    kitSection(
      'A memo',
      children: [kitSpan(KitSpan.margin, kitSpecimenMemo())],
    ),
    kitSection(
      'A goal\'s memo slip',
      children: [kitSpan(KitSpan.margin, kitSpecimenMemoSlip())],
    ),
    kitSection(
      'Done',
      children: [kitSpan(KitSpan.main, kitSpecimenDoneHead())],
    ),
    kitSection(
      'Saved before',
      children: [kitSpan(KitSpan.main, kitSpecimenBeforeRow())],
    ),
  ],
);

/// The goal behind: Lisbon in May.
KitGoal get _lisbon => kitGoals.firstWhere((g) => g.behind);

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// October's spending memo: Dining out over budget, and the café that
/// took it there.
Widget kitSpecimenMemo() => LedgerMemo(
  text: Text('$kitInsightCategory is\n'),
  over: Text('${KitFormat.money(kitInsightOver)} over'),
  textAfter: Text('\nbudget.'),
  seal: LedgerSeal(
    kicker: Text(kitInsightCategory.split(' ').first),
    value: Text('Over'),
    foot: Text('+${KitFormat.money(kitInsightOver)}'),
    tone: LedgerSealTone.over,
  ),
  leading: const LedgerMonogram(
    kitInsightMerchant,
    size: LedgerMonogramSize.dense,
  ),
  note: Text('$kitInsightVisits visits to $kitInsightMerchant\ncame to '),
  noteAmount: Text(KitFormat.money(kitInsightAmount)),
  noteAfter: Text('.'),
  onTap: () {},
);

/// Lisbon in May, behind: its note, and the two ways to add to it.
Widget kitSpecimenMemoSlip() => LedgerMemoSlip(
  label: Text(_lisbon.status),
  note: Text(_lisbon.note),
  actions: [
    // `.memo-acts .btn`: the compact 40.
    LedgerButton.filled(
      Text('Add ${KitFormat.money(kitAddAmount, showCents: false)}'),
      size: LedgerButtonSize.medium,
      onPressed: () {},
    ),
    LedgerButton(
      Text('Add money'),
      icon: const Icon(LucideIcons.plus),
      size: LedgerButtonSize.medium,
      onPressed: () {},
    ),
  ],
);

/// The transfer sent: $500.00 on its way to Savings.
Widget kitSpecimenDoneHead() => LedgerDoneHead(
  // "Transfer sent ·" the page's time (capture: 7:40 PM).
  meta: Text('Transfer sent · 7:40 PM'),
  title: Text('${KitFormat.money(kitTransferAmount)} is on its way to'),
  emphasis: Text(kitTo.$2),
);

/// The cinema split evenly: Maren paid, Jonah owes half.
// Cinema Lumen on Mon, Oct 26,
// $28.00, $14.00 each, with Jonah Reyes.

/// Lisbon's contributions before the eight shown, summed on one row.
// six contributions before Apr 1,
// +$1,390.00.
Widget kitSpecimenBeforeRow() => const LedgerBeforeRow(
  title: Text('Saved before Apr 1'),
  value: LedgerAmount(1390, tone: LedgerTone.moneyIn, showSign: true),
  subtitle: Text('6 contributions'),
);
