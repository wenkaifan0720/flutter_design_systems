import 'package:stint_gloss/fonts.dart';
import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/pages.dart';

// A key of the bar has its word under it. It is measured down its middle, which
// in some words is a gap between two letters.
const _word = 'the word under a key is measured with it in some keys only';

void main() => checkPages(
  design: 'gloss_ui',
  app: (launch, repository) =>
      StintGloss(launch: launch, repository: repository),
  loadFonts: loadGlossSiteFonts,
  roles: (width) {
    final phone = width < 600;
    return {
      'the clock': (phone ? 52 : 62, {700}),
      'a figure': (32, {700}),
      if (!phone) "a page's title": (24, {700}),
      "the name of a thing, a phone's title": (18, {600}),
      'a row, a key, a field, running words': (15, {400, 500, 600}),
      'under a name, over a field': (14, {400, 600}),
      'the head over a list, what is small': (13, {400, 500, 600, 700}),
    };
  },
  sizesUnless: const {
    '"Settings" is 38 high': _word,
    '"Settings" of 38': _word,
    '"Tasks" is 55 high': _word,
    '"Tasks" of 55': _word,
    '("Close") and':
        "a notice's Close is a sign without a key round it: what is "
        'measured is the notice',
    '"The new names stay" stands -1':
        'the notice stands in the middle with its Close, which is no word',
    '70.5 ("2 waiting for you")':
        'the bead on the corner of a folder is measured with the folder',
    'cards begin at 32 ("Thu,':
        'the arrow before a day is measured, and it turns when the day opens',
  },
);
