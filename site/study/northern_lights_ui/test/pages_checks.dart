import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'northern_lights_ui',
  app: (launch, repository) =>
      StintNorthernLights(launch: launch, repository: repository),
  loadFonts: auroraLoadFonts,
  sizesUnless: {
    'Search is 36 ("Search or ask") and 38 ("Search")':
        'both are 38 with their lines, but the line of the one in the side list '
        'is too faint to be measured',
    'AuroraButton is 32 ("Undo")':
        'the key in a notice is as low as the notice',
    '("Cancel") and': 'a sign without a ground has no height of its own',
    'words: "Undo" begins at': 'it comes after a sentence, and only by chance near the line of a name over it',
  },
);
