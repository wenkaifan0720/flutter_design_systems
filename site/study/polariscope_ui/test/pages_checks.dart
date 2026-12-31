import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'polariscope_ui',
  app: (launch, repository) =>
      StintPolariscope(launch: launch, repository: repository),
  loadFonts: polariscopeLoadFonts,
  soft: true,
  film: true,
  columnsUnless: {
    'the talk under "Field guide" stands from': 'the sign before the name of a project is drawn, not a letter of a font of signs, so the check begins the head at the name',
  },
  sizesUnless: {
    '"The new names stay" stands -20': 'the notice itself stands in the middle; the key that closes it comes after its words',
    '("Attachments")':
        'the place to drop files is a field, and its words stand inside it',
    for (final at in ['32 ("Close")', '34 ("Undo")']) at: 'the keys of a notice have no face: the check finds the colours of the film under them',
  },
);
