import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintFluent2Design(launch: launch, repository: repository),
);
