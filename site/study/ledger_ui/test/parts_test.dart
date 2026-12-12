import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintLedger(launch: launch, repository: repository),
);
