import 'package:stint_appliance/stint_appliance.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintAppliance(launch: launch, repository: repository),
);
