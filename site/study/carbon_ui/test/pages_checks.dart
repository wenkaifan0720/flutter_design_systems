import 'package:carbon_ui/carbon_ui.dart' show carbonLoadFonts;
import 'package:stint_carbon/stint_carbon.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'carbon_ui',
  app: (launch, repository) =>
      StintCarbon(launch: launch, repository: repository),
  loadFonts: carbonLoadFonts,
  sizesUnless: const {
    '58 ("Proof the studio map")':
        'Carbon\'s list one puts in order has its grips before the marks',
    '32 ("Undo")': 'a notification of Carbon\'s has its small button',
    '48 ("Cancel")':
        'the bar of a spoken message is read with the key at its start',
  },
);
