import 'package:frosted_ui/frosted_ui.dart' show frostedLoadFonts;
import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/pages.dart';

const _rim = 'its rim of light on the light foot is not read at one end';

void main() => checkPages(
  design: 'frosted_ui',
  app: (launch, repository) =>
      StintFrosted(launch: launch, repository: repository),
  loadFonts: frostedLoadFonts,
  fieldInset: const {
    402: (1, _rim),
    834: (1, _rim),
    1440: (1, _rim),
    1920: (1, _rim),
  },
  roles: (width) => {
    'the timer': (
      switch (width) {
        < 600 => 45.9,
        < 1024 => 68,
        _ => 58,
      },
      const {500},
    ),
    'a figure of the report': (40, const {500}),
    'a page\'s title': width < 1024 ? (20, const {600}) : (28, const {500}),
    'what an empty page says': (28, const {500}),
    'a total': (20, const {500, 600}),
    'a heading': (16, const {600}),
    'a name, and what one reads': (16, const {400, 500}),
    'a second line': (14, const {400}),
    'a key': (14, const {500, 600}),
    'a label': (12, const {400, 500, 600, 700}),
  },
  sizesUnless: const {
    '("Month")': 'a figure of a date is read alone or with its field',
    '"Month" is': 'a figure of a date is read alone or with its field',
    '("Select date")': 'the key in a field has room round it there',
    'stands 15 beside the middle':
        'its mark stands before its words, which the check reads from',
    '"Proof the studio map, Open studio, Running timer")':
        'a row of the plan is a pane of its own within its card',
    'FrostedMultiSelect with a sign': 'a cross is read with its chip',
    '40 ("Dictate")':
        'the rounds in a message field are as large as its send button',
  },
);
