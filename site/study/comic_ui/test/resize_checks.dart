import 'package:stint_comic/stint_comic.dart';

import '../../stint_core/test/support/field_nodes.dart';
import '../../stint_core/test/support/resting.dart';

void main() {
  checkFieldNodes(
    (launch, repository) => StintComic(launch: launch, repository: repository),
  );
  checkResting(
    (launch, repository) => StintComic(launch: launch, repository: repository),
  );
}
