import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_parts.dart';
import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'sketch_ui',
  app: (launch, repository) =>
      StintSketch(launch: launch, repository: repository),
  loadFonts: sketchLoadFonts,
  // Its lines wander by hand: a key is as high as its place.
  soft: true,
  sizesUnless: const {
    // The hand is set a third larger than the print to look as large.
    '"Undo" is 20': 'the hand looks as large as the print beside it',
    '"Plate 7" is': 'the hand looks as large as the print beside it',
    '"Add files"': 'the button in the place for files is a small one',
    '0h" is': 'an empty day is a line and its name, which is read',
    '("Tally")': 'the notice lies over that row',
    'marks have their middle at 32.5':
        'one box, whose line runs past its corners',
    'marks have their middle at 319.5':
        'one box, whose line runs past its corners',
    'marks have their middle at 134.5':
        'one box, whose line runs past its corners',
    '("Texts")': 'a file stands a step in from its folder',
    'stay" stands -1': 'the key that shuts it stands at its end',
  },
  switchesUnless: {
    for (final sign in [LucideIcons.columns3, LucideIcons.list])
      '"${String.fromCharCode(sign.codePoint)}" is gone':
          'the tick of the chosen one stands where its sign did',
  },
);
