import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintSketch(launch: launch, repository: repository),
);
