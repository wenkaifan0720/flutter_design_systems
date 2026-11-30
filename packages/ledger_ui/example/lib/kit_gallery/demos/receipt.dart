/// What the ledger prints on its light paper ([LedgerSlip]): a
/// transaction's receipt ([LedgerReceipt]: the guilloche band, its kind and
/// number, the merchant, the engraved figure with its seal, the tear line
/// ([LedgerStub]) and its key and value lines), and a transfer drawn as a
/// cheque ([LedgerCheque]) as it is filled in, read back under review, and
/// sent with its stamp. Every word and figure is the sample bank's (wren.dart).
library;

import 'package:ledger_ui/ledger_ui.dart';

import '../kit_format.dart';
import '../kit.dart';

Widget kitReceiptDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Receipts',
  sections: [
    kitSection(
      'A card purchase, pending',
      children: [kitSpan(KitSpan.main, kitSpecimenReceipt())],
    ),
    kitSection(
      'Money in',
      children: [kitSpan(KitSpan.main, kitSpecimenReceiptIncome())],
    ),
    kitSection(
      'A slip and its tear line',
      children: [kitSpan(KitSpan.margin, kitSpecimenSlip())],
    ),
    kitSection(
      'A page\'s own slip: the band and the head',
      children: [kitSpan(KitSpan.main, kitSpecimenSlipHead())],
    ),
  ],
);

/// A record's day as its seal stamps it: "Oct 28".
String _stamp(DateTime d) => KitFormat.date(d);

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// This morning's coffee, still pending on the Wren Card: the ink's seal,
/// and its category with the Change beside it.
Widget kitSpecimenReceipt() => LedgerReceipt(
  kind: 'Wren · Transaction',
  number: 'No. ${kitBlueFern.id.toUpperCase()}',
  leading: LedgerMonogram(kitBlueFern.title, size: LedgerMonogramSize.record),
  name: kitBlueFern.title,
  subtitle: '$kitBlueFernCategory · $kitBlueFernAccount',
  figure: LedgerFigure(kitBlueFern.amount),
  seal: LedgerSeal(
    kicker: kitBlueFern.account,
    value: 'Pending',
    foot: _stamp(kitBlueFern.at),
    tone: LedgerSealTone.plain,
  ),
  details: [
    const LedgerKeyValue('Status', 'Pending'),
    const LedgerKeyValue('Date', kitBlueFernLong),
    LedgerKeyValue('Time', kitBlueFern.time),
    const LedgerKeyValue('Card', kitBlueFernAccount),
    LedgerKeyValue(
      'Category',
      kitBlueFernCategory,
      action: LedgerButton(
        'Change',
        size: LedgerButtonSize.small,
        onPressed: () {},
      ),
    ),
  ],
);

/// The paycheck landed in Everyday: the green seal, the plus on the figure.
Widget kitSpecimenReceiptIncome() => LedgerReceipt(
  kind: 'Wren · Money in',
  number: 'No. ${kitPaycheck.id.toUpperCase()}',
  leading: LedgerMonogram(
    kitPaycheck.title,
    tone: LedgerMonogramTone.moneyIn,
    size: LedgerMonogramSize.record,
  ),
  name: kitPaycheck.title,
  subtitle: '${kitPaycheck.subtitle} · $kitPaycheckAccount',
  figure: LedgerFigure(
    kitPaycheck.amount,
    tone: LedgerTone.moneyIn,
    showSign: true,
  ),
  seal: LedgerSeal(
    kicker: kitPaycheck.account,
    value: 'Received',
    foot: _stamp(kitPaycheck.at),
  ),
  details: [
    const LedgerKeyValue('Status', 'Posted'),
    const LedgerKeyValue('Date', kitPaycheckLong),
    LedgerKeyValue('Time', kitPaycheck.time),
    LedgerKeyValue('From', kitPaycheck.title),
    const LedgerKeyValue('To', kitPaycheckAccount),
  ],
);

/// A slip of the light paper holding a record's lines, torn off under them.
Widget kitSpecimenSlip() => LedgerSlip(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    // The lines kept off the slip's edges, as a receipt's are; the tear line
    // runs edge to edge, its notches cut from them.
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
        child: LedgerRows(
          children: [
            const LedgerKeyValue('Status', 'Pending'),
            LedgerKeyValue('Time', kitBlueFern.time),
          ],
        ),
      ),
      const LedgerStub(),
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 6),
        child: LedgerRows(
          children: [LedgerKeyValue('Card', kitBlueFernAccount)],
        ),
      ),
    ],
  ),
);

/// The new goal's form slip as the page prints it: the guilloche band,
/// then its kind and class over its first field.
// Wren · New goal, Savings, the Name field.
Widget kitSpecimenSlipHead() => LedgerSlip(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const LedgerSlipBand(),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LedgerSlipHead('Wren · New goal', 'Savings'),
            KitTyped(
              '',
              (name) => LedgerField(
                labelText: 'Name',
                controller: name,
                hintText: 'What are you saving for?',
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);
