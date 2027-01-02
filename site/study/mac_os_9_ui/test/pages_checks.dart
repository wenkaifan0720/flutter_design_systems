import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:stint_mac_os_9/stint_mac_os_9.dart';

import '../../stint_core/test/support/pages.dart';

const _bar =
    'the talk keeps clear of its scroll bar, over which the field runs';
const _title = "a window's title stands in the middle of its bar";
const _letters = "a button's letters are the system's, a list's are smaller";

void main() => checkPages(
  design: 'mac_os_9_ui',
  app: (launch, repository) =>
      StintMacOs9(launch: launch, repository: repository),
  loadFonts: macOs9LoadFonts,
  talkStays: true,
  fieldInset: const {834: (-10, _bar), 1440: (-10, _bar), 1920: (-10, _bar)},
  talkBar: const {1440: 15, 1920: 15},
  taskFieldInset: const {},
  sizesUnless: const {
    'notice: ': 'a notice is a little window in the corner',
    'MacOs9KeyedButton is 28': "a notice's button is as low as the notice",
    '"Filters" of 20': 'a push button is 20 high, a field 24',
    '"Undo" is': _letters,
    'beside "Cover"': _letters,
    'words after a mark begin at 40 ("Fri':
        'a triangle that unfolds is smaller than a folder',
    '"Lesser celandine" begins': 'the names stand in a box',
  },
  columnsUnless: const {
    '"Today" begins': _title,
    '"Tasks" begins': _title,
    '"New task" begins': _title,
    '"Task details" begins': _title,
    '"Projects" begins': _title,
    '"Time" begins': _title,
    '"Settings" begins': _title,
    '"Field guide" begins': _title,
    'the talk under "Field guide"': "a window's boxes end its bar",
    'the dots of a chat': "a menu hangs from its sign's start",
  },
);
