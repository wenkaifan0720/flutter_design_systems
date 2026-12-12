import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
);
