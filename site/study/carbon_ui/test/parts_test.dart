import 'package:stint_carbon/stint_carbon.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintCarbon(launch: launch, repository: repository),
);
