import 'package:flutter_test/flutter_test.dart';
import 'package:stint_terminal/stint_terminal.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../../stint_core/test/support/parts.dart';

void main() {
  // Terminal lays its parts out on a grid of its own font's cells, so a fit
  // is judged in that font, as the kit's own tests judge it: in Flutter's
  // test font every glyph is as wide as the font is tall.
  setUpAll(termLoadFonts);
  checkParts(
    app: (launch, repository) =>
        StintTerminal(launch: launch, repository: repository),
  );
}
