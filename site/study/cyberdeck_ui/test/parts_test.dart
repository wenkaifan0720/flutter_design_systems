import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintCyberdeck(launch: launch, repository: repository),
);
