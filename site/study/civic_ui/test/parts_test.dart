import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
);
