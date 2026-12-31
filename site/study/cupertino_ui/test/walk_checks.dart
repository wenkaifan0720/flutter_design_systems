import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/walk.dart';
import 'fonts.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintCupertino(launch: launch, repository: repository),
  loadFonts: loadSystemFont,
  design: 'cupertino_ui',
);
