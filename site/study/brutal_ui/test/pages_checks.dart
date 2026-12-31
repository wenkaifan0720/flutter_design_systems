import 'package:brutal_ui/brutal_ui.dart';
import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'brutal_ui',
  app: (launch, repository) =>
      StintBrutal(launch: launch, repository: repository),
  loadFonts: brutalLoadFonts,
  columnsUnless: {
    for (final (talk, head) in [
      ('579 to 1725', '547 to 86'),
      ('259 to 1405', '227 to 54'),
      ('747 to 1547', '715 to 1579'),
      ('427 to 1227', '395 to 1259'),
      ('187 to 987', '155 to 1019'),
    ])
      'stands from $talk, the head from $head': 'a key of the head is a cell that ends on the rule of the sheet, as far out as the margin is wide',
  },
  sizesUnless: {
    for (final sign in ['Search or ask', 'New'])
      'row: "$sign" is':
          'the cells of a bar are all as high as the bar: what differs is how '
          'far their signs reach down to its rule',
    'stands -27 beside the middle':
        'its Close stands after Undo: the frame of all three is in the middle',
    for (final at in [88, 264])
      'cards begin at $at':
          'rows go to the sheet\'s edge, where the rule of a place meets the '
          'rule beside it',
    for (final keys in [
      'BrutalButton is 46',
      'BrutalButton is 38',
      '"Search tasks" is 48 high beside',
      '"Search tasks" is 40 high beside',
    ])
      keys:
          'the rule under a button and its hard shadow are one black: the edge '
          'between them shows only where it lies between two points',
    'Search is 40 ("Search tasks") and 48 ("Search or ask")':
        'the way to Search is a row of the list between two rules, not a field',
    for (final high in [36, 44])
      'BrutalIconButton with a sign is $high ("Cancel")':
          'Cancel has no frame: what is measured is the field it stands in',
    'marks have their middle at 297.5': 'a file stands in its folder',
  },
);
