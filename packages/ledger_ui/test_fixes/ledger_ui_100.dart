// Each name ledger_ui 1.0.0 renamed, used once; dart fix renames it (ledger_ui_100.dart.expect).
import 'package:ledger_ui/ledger_parts.dart';

dynamic d;

void constructors() {
  LedgerFile(d, bytes: d, error: d);
}

void types(
  LedgerPillTone a0,
  LedgerBarTone a1,
  LedgerFigureTone a2,
  LedgerFile a3,
) {
  a3.error;
}
