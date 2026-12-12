import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintFrosted(launch: launch, repository: repository),
);
