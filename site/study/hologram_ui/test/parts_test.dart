import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintHologram(launch: launch, repository: repository),
);
