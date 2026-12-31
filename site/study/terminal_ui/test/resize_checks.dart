import 'package:stint_terminal/stint_terminal.dart';

import '../../stint_core/test/support/resting.dart';

void main() {
  checkResting(
    (launch, repository) =>
        StintTerminal(launch: launch, repository: repository),
  );
}
