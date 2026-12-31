import 'package:stint_terminal/design/theme.dart' show siteStyles;
import 'package:stint_terminal/stint_terminal.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../../stint_core/test/support/walk.dart';

void main() => checkWalk(
  app: (launch, repository) =>
      StintTerminal(launch: launch, repository: repository),
  loadFonts: termLoadFonts,
  design: 'terminal_ui',
  styles: siteStyles.keys.toList(),
);
