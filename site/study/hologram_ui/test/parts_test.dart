import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintHologram(launch: launch, repository: repository),
  // An entry's start is a picker that opens a window, not a typed field: the
  // edition's own test walks it.
  without: {Without.segmentedStart},
);
