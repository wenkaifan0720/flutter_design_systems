import 'package:streamline_ui/streamline_ui.dart' show streamlineLoadFonts;
import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/pages.dart';

const _shade = 'its bezel throws a shade of 2 round it, which the check reads';
const _bare = 'a flat key has no face: the check reads its sign for one';

void main() => checkPages(
  design: 'streamline_ui',
  app: (launch, repository) =>
      StintStreamline(launch: launch, repository: repository),
  loadFonts: streamlineLoadFonts,
  fieldInset: const {
    402: (-2, _shade),
    834: (-2, _shade),
    1440: (-2, _shade),
    1920: (-2, _shade),
  },
  sizesUnless: const {
    'StreamlineButton is 44 ("New task") and 46 ("Filters")':
        'one face: on the page the shade under it is read with it',
    'StreamlineButton is 36 ("New task") and 38 ("Filters")':
        'one face: on the page the shade under it is read with it',
    'StreamlineIconButton with a sign': _bare,
    '"Search or ask" is 29 high': _bare,
    'high beside "Close"': _bare,
    '"UNDO" is 12.5 beside':
        'engraved capitals, set a step smaller to look as large as the words',
    '("Attachments")': 'the place to drop files is no row of their list',
    '"15h 45m of 20h, Hours this week"':
        'its card is pressed as a whole, and its shade read as its edge',
  },
);
