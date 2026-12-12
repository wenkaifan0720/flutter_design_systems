import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintMinimal(launch: launch, repository: repository),
);
