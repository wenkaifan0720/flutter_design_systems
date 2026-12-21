import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
  // Civic has no hover card: a teammate's avatar names them in a tooltip,
  // and the Team tab says the rest.
  without: {Without.hoverCard},
);
