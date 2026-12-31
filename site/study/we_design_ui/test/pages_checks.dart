import 'package:stint_we_design/stint_we_design.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() => checkPages(
  design: 'we_design_ui',
  app: (launch, repository) =>
      StintWeDesign(launch: launch, repository: repository),
  loadFonts: loadTestFonts,
  sizesUnless: const {
    // How high the letters are drawn differs by a pixel between systems.
    'row: "Switch task" is':
        'the running task itself is the way to another: two lines of words, '
        'with no ground of their own',
    'WeIconButton with a sign is 24 ("More")':
        "a sign in a bar has no ground of its own; the field's is read for the "
        "microphone's, and the key that sends is a filled one",
    'WeIconButton with a sign is 32 ("Send") and 40 ("Cancel")':
        "the green key stands in the field with room round it; the cross has no "
        "ground, and is pressed as high as the field",
  },
);
