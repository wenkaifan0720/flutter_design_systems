import 'package:cyberdeck_ui/cyberdeck_ui.dart' show cyberdeckLoadFonts;
import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'cyberdeck_ui',
  app: (launch, repository) =>
      StintCyberdeck(launch: launch, repository: repository),
  loadFonts: cyberdeckLoadFonts,
  sizesUnless: const {
    'is 36 high beside "Filters" of 40':
        'the bar under a button\'s face is read with it: the face is 36',
  },
  // The look's own sizes.
  roles: (width) => {
    'the timer': (64, const {800}),
    'a total': (40, const {800}),
    'a page\'s name': (28, const {800}),
    'a week, and the name of a sheet': (24, const {800}),
    'a heading on a card': (17, const {700}),
    'what one reads, a name and a button': (15, const {400, 600, 700, 800}),
    'a second line, and a choice': (13.5, const {400, 600, 700}),
    'a readout and a label': (12, const {700}),
    'a count in a mark': (11, const {700}),
    if (width < 1000) 'a place in the bar': (11.5, const {700}),
    if (width > 1000) 'a line of the side list': (14, const {400, 700}),
  },
);
