import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'pixel_art_ui',
  app: (launch, repository) =>
      StintPixelArt(launch: launch, repository: repository),
  loadFonts: pixelLoadFonts,
  // Pixel's letters have one weight, and sizes that are whole pixels apart.
  roles: (_) => const {
    'a figure alone': (48, {400}),
    'a page': (40, {400}),
    'a heading and a name': (24, {400}),
    'words': (20, {400}),
  },
  sizesUnless: const {
    '("Undo")': 'a link in a line has the height of its words',
    '("Open the talk in': 'a sign alone, read with the light on its window',
    '("Task actions': 'a sign alone has no key under it',
    'PixelSwitch with a sign is': 'read with the light at the head of a window',
    'PixelCheckbox is': 'read with the light at the head of a window',
    '38 ("T': 'the cursor stands before the mark of the open place',
    '38 ("Sign out")': "as high as the others: the card's grain runs into it",
    'unread, Working"':
        "a companion is as high as it is drawn, no key's height",
    '0h" is': 'an empty day is a line and its name, which is read',
    '("Texts")': 'a file stands a step in from its folder',
    '("Tue, ': 'read with the light at the head of a window',
    '("Quill"), ': 'the notice lies over that row',
  },
  columnsUnless: const {
    'the talk under "Quill"': 'the head begins with a portrait, not a word',
    'the talk under "Tally"': 'the head begins with a portrait, not a word',
  },
);
