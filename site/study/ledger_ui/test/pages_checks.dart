import 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;
import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'ledger_ui',
  app: (launch, repository) =>
      StintLedger(launch: launch, repository: repository),
  loadFonts: ledgerLoadFonts,
  sizesUnless: const {
    '"The new names stay" stands 20':
        'the notice itself stands in the middle, with a mark before its words',
    '("Attachments:':
        'where files are dropped is a field with room of its own at its sides',
  },
  roles: (width) {
    final phone = width < 600;
    return {
      'the clock': (60, {400}),
      if (!phone) "a page's title": (38, {400}),
      "the book's name, a sheet's title, a figure": (28, {400}),
      "the name of a thing, a phone's title": (24, {400}),
      "a figure's unit": (16.8, {400}),
      'a row, a key, a field, running words': (15, {400, 500, 600}),
      'hours in their columns': (14, {400, 500, 600}),
      'under a name': (13, {400, 500, 600}),
      'what is small': (12, {400, 500, 600}),
      "a head's capitals, the word under a sign": (11, {400, 500, 600}),
    };
  },
);
