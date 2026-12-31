import 'package:one_design_ui/one_design_ui.dart' show oneLoadFonts;
import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'one_design_ui',
  app: (launch, repository) =>
      StintOneDesign(launch: launch, repository: repository),
  loadFonts: oneLoadFonts,
  // The system's own sizes.
  roles: (width) => {
    'the timer': (width < 600 ? 60 : 76, const {400}),
    'a phone\'s place, and a total': (31.5, const {600}),
    'a page\'s name': (21.6, const {700}),
    'a name, a value and a heading': (17.8, const {400, 500, 600, 700}),
    'a button at the foot': (17, const {600}),
    'a column of the board': (16, const {600}),
    'a line of a menu': (15.7, const {400}),
    'a choice': (15.3, const {400, 700}),
    'what one reads, and a button': (15.2, const {400, 500, 600}),
    'how long, at a row\'s end': (15, const {400}),
    'a notice': (14.7, const {400}),
    'its word': (14.6, const {600}),
    'a chip and a count': (14, const {400, 600, 700}),
    'the name of a list': (13.6, const {600}),
    'a second line': (13.1, const {400, 600}),
    'a note': (12, const {500}),
    if (width < 600) 'a place in the bar': (10.3, const {500, 700}),
  },
  sizesUnless: const {
    '"Search" is 38 high beside "Filters" of 40':
        'it is 40 with its light rim, which is not read on the light page',
    '44 ("Undo")': 'the word on a notice has no face: the check reads its room',
  },
);
