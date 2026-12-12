import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintNeumorphism(launch: launch, repository: repository),
);
