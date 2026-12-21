import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintLedger(launch: launch, repository: repository),
  // Ledger has no tree nor hover card: its projects stand in a group of rows
  // under each client, and a teammate's avatar names them in a tooltip,
  // the Team tab saying the rest.
  without: {Without.tree, Without.hoverCard},
);
