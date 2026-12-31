import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) =>
        StintPixelArt(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) =>
        StintPixelArt(launch: launch, repository: repository),
  );
}
