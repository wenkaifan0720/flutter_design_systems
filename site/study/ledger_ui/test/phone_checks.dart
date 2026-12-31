import 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;
import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: ledgerLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintLedger(launch: launch, repository: repository),
  );
}
