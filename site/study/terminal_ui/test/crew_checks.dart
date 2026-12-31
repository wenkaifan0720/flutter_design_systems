import 'package:stint_terminal/stint_terminal.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  design: 'terminal_ui',
  app: (launch, repository) =>
      StintTerminal(launch: launch, repository: repository),
  loadFonts: termLoadFonts,
);
