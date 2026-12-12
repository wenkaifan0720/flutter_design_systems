import 'package:stint_comic/stint_comic.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintComic(launch: launch, repository: repository),
);
