import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintNeumorphism(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintNeumorphism(launch: launch, repository: repository),
  );
}
