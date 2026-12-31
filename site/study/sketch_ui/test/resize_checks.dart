import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintSketch(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintSketch(launch: launch, repository: repository),
  );
}
