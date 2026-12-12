import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintGloss(launch: launch, repository: repository),
);
