import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:stint_civic/fonts.dart';
import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'civic_ui',
  app: (launch, repository) =>
      StintCivic(launch: launch, repository: repository),
  loadFonts: loadCivicSiteFonts,
  switchesUnless: {
    // The tick is a letter of the font of signs.
    '"${String.fromCharCode(LucideIcons.check.codePoint)}" moves':
        'a tick stands on what is chosen, for who does not see the colour',
  },
  sizesUnless: {
    for (final at in ['45 ("Keep three', '39 ("Check the'])
      'marks have their middle at $at':
          'the rule at the start of the card that waits, and the notice over '
          'a row, are measured as part of the mark',
    '"New task" is 18 beside':
        'the words of a button have one size on every page; what it stands '
        'beside is the caption over the lists',
  },
);
