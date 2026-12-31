import 'package:stint_lacquer/fonts.dart';
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/pages.dart';

// A programme's frame has a second line inside it.
const _frame = 'what is measured is the inner line of a frame of two lines';

void main() => checkPages(
  design: 'lacquer_ui',
  app: (launch, repository) =>
      StintLacquer(launch: launch, repository: repository),
  loadFonts: loadLacquerSiteFonts,
  roles: (width) {
    final phone = width < 600;
    return {
      'the clock': (phone ? 44 : 58, {400}),
      'a figure': (30, {400}),
      if (!phone) "a page's title": (27, {400}),
      "a programme's title, a phone's": (22, {400}),
      'the name of a thing': (18, {400}),
      'a row, a field, running words': (15.5, {400, 500, 600}),
      'under a name, on a key, what is small': (13.5, {400, 500, 600}),
      'a count on a letter, a place under its sign': (12, {500, 600}),
      'the head over a list': (11.5, {600}),
    };
  },
  sizesUnless: const {
    '"UNDO" is 13.5':
        "a key's words are capitals, a step smaller: so they are "
        'as tall as the words beside them',
    'cards end at 379': _frame,
    'cards end at 803': _frame,
    'cards end at 1401': _frame,
    'cards end at 685':
        'the files stand on the page itself, in two columns: what '
        'is measured is a mark of the other one',
    '32 ("Remove ': 'a tag in a field',
  },
);
