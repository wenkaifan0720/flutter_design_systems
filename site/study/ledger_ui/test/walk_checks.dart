import 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;
import 'package:stint_ledger/design/theme.dart' show siteStyles;
import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintLedger(launch: launch, repository: repository),
  loadFonts: ledgerLoadFonts,
  design: 'ledger_ui',
  styles: siteStyles.keys.toList(),
);
