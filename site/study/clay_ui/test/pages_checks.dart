import 'package:clay_ui/clay_ui.dart';
import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'clay_ui',
  app: (launch, repository) =>
      StintClay(launch: launch, repository: repository),
  loadFonts: clayLoadFonts,
  soft: true,
  sizesUnless: {
    '"The new names stay" stands -': 'the notice itself stands in the middle; the key that closes it comes after its words',
    for (final at in ['41 ("Print', '42 ("Describe', '145 ("Print'])
      'marks have their middle at $at': 'the shade at the start of pressed clay is measured as part of the mark',
    'cards begin at 120': 'clay has no line at its edge: what is measured is where its light begins',
    'is 40 ("Cancel")':
        'a sign without a ball has no height of its own; its place is measured',
  },
);
