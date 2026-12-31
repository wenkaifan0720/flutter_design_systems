import 'package:hologram_ui/hologram_ui.dart';
import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'hologram_ui',
  app: (launch, repository) =>
      StintHologram(launch: launch, repository: repository),
  loadFonts: hologramLoadFonts,
  fieldInset: {
    for (final width in [402, 834, 1440, 1920])
      width: (-2, 'the light round its line'),
  },
  sizesUnless: {
    'HologramButton is 39 ("Switch task") and 41 ("Send now")':
        'the main one has light round it',
    'HologramField with a sign is':
        'the tags in a field are measured, not the field',
    'HologramSwitch with a sign is 28': 'one that is on has light round it',
  },
);
