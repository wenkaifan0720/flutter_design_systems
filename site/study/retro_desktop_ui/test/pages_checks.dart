import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/pages.dart';

const _box =
    'the talk stands in a sunken box, and its field is as wide as that';

void main() => checkPages(
  design: 'retro_desktop_ui',
  app: (launch, repository) =>
      StintRetroDesktop(launch: launch, repository: repository),
  loadFonts: retroDesktopLoadFonts,
  talkStays: true,
  fieldInset: {
    for (final width in const [402, 834, 1440, 1920]) width: (-15, _box),
  },
  taskFieldInset: const {},
  sizesUnless: const {
    'is 34 high beside':
        'both are 38 as drawn: the check reads the white inside the frame',
    'is 20 beside':
        "the machine's own letters, which are as high as the other face's "
        'at 14 to 17',
    '"Task actions': 'three dots have no key under them',
    '("Choose files") and': "the drop box's own key, a part of the box",
  },
  columnsUnless: const {
    '"Field guide" begins': "a window's title stands in the middle of its bar",
    '"New task" begins': "a window's title stands in the middle of its bar",
    '"Task details" begins': "a window's title stands in the middle of its bar",
  },
);
