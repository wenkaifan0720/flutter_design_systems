import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/crew.dart';
import 'fonts.dart';

void main() => checkCrew(
  design: 'cupertino_ui',
  app: (launch, repository) =>
      StintCupertino(launch: launch, repository: repository),
  loadFonts: loadSystemFont,
);
