import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  app: (launch, repository) =>
      StintRetroDesktop(launch: launch, repository: repository),
);
