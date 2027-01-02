import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:stint_windows_95/stint_windows_95.dart';

import '../../stint_core/test/support/pages.dart';

const _bar =
    'the talk keeps clear of its scroll bar, over which the field runs';
const _branch = "a tree's signs stand at its branches";

void main() => checkPages(
  design: 'windows_95_ui',
  app: (launch, repository) =>
      StintWindows95(launch: launch, repository: repository),
  loadFonts: win95LoadFonts,
  talkStays: true,
  fieldInset: const {834: (-10, _bar), 1440: (-10, _bar), 1920: (-10, _bar)},
  talkBar: const {1440: 15, 1920: 15},
  taskFieldInset: const {},
  sizesUnless: const {
    'Win95IconButton with a sign is 30':
        "a title bar's buttons are lower than the page's",
    'notice: ': 'a notice is a little window in the corner',
    '"Projects"), 27': _branch,
    '"Chats"), 27': _branch,
    '"Texts"), 364.5': _branch,
    // The same in a window on the desktop.
    '"Projects"), 147': _branch,
    '"Chats"), 147': _branch,
    '"Texts"), 383.5': _branch,
    'words after a mark begin at 37 ("Fri':
        'a box that unfolds is smaller than a folder',
    'words after a mark begin at 287 ("Fri':
        'a box that unfolds is smaller than a folder',
  },
  columnsUnless: const {
    'the dots of a chat': "a menu hangs from its sign's start",
  },
);
