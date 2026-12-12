import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintBrutal(launch: launch, repository: repository),
);
