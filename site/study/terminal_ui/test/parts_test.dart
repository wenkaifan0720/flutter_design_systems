import 'package:stint_terminal/stint_terminal.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintTerminal(launch: launch, repository: repository),
);
