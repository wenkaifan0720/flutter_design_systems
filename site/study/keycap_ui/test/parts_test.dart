import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintKeycap(launch: launch, repository: repository),
);
