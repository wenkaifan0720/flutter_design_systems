import 'package:stint_terminal/stint_terminal.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'terminal_ui',
  app: (launch, repository) =>
      StintTerminal(launch: launch, repository: repository),
  loadFonts: termLoadFonts,
  fieldInset: {
    for (final width in const [402, 834, 1440, 1920])
      width: (-5, 'a frame runs through the middle of the cells round it'),
  },
  taskFieldInset: {
    for (final width in const [402, 834, 1440, 1920])
      width: (4, 'the comments begin where the words in its frame do'),
  },
  sizesUnless: const {
    '("studio-map-proof-3.pdf")':
        "a file's kind is written in cells, and an F is narrower than its own",
    'marks have their middle at 24 ("Done")':
        'a mark is a character, and a check is not in the middle of its cell',
    '"Search or ask': 'its slash is taller than the brackets round it',
  },
);
