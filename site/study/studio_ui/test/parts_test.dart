import 'package:stint_studio/stint_studio.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintStudio(launch: launch, repository: repository),
);
