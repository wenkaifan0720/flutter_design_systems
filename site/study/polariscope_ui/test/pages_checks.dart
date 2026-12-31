import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'polariscope_ui',
  app: (launch, repository) =>
      StintPolariscope(launch: launch, repository: repository),
  loadFonts: polariscopeLoadFonts,
  soft: true,
  columnsUnless: {
    'the talk under "Field guide" stands from': 'the sign before the name of a project is drawn, not a letter of a font of signs, so the check begins the head at the name',
  },
  sizesUnless: {
    '"The new names stay" stands -20': 'the notice itself stands in the middle; the key that closes it comes after its words',
    '("Attachments")':
        'the place to drop files is a field, and its words stand inside it',
    '("Day") and': 'the parts of a date have no edge in their field: the check finds the colours of its film',
    for (final at in [
      '35.5 ("All',
      '38 ("Tally',
      '36 ("Time',
      '39.5 ("Quill',
      '42 ("Today"), 44 ("Tally"), 46.5',
    ])
      'marks have their middle at $at':
          'the bands of the row that is open are measured as part of its mark',
  },
);
