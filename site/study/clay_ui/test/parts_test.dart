import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintClay(launch: launch, repository: repository),
);
