import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() {
  const shadow =
      "a main button's hard shadow is counted; the button is 32 as the others";
  checkPages(
    design: 'ant_design_ui',
    app: (launch, repository) =>
        StintAntDesign(launch: launch, repository: repository),
    loadFonts: loadTestFonts,
    sizesUnless: const {
      '" is 34 high beside "': shadow,
      '" of 34': shadow,
      '") and 34 ("': shadow,
      'AntDropdown is ':
          'the first row of an open menu has the focus and a line round it, the '
          'others have no ground; each is 32',
      ' ("Print attendance sheets")':
          "an empty box's thin line is read as a sign, its middle is the ticked"
          " box's",
    },
  );
}
