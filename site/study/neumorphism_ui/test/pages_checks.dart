import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'neumorphism_ui',
  app: (launch, repository) =>
      StintNeumorphism(launch: launch, repository: repository),
  loadFonts: neumorphicLoadFonts,
  sizesUnless: {
    for (final at in [32.5, 128.5, 989])
      'marks have their middle at $at ("Print':
          'the shade a box that is pressed in throws is measured as part of it',
    for (final at in [33, 170, 473])
      'marks have their middle at $at ("Quill")':
          'the light beside a raised disc is measured as part of it',
    '("Dismiss") and 4':
        'the key that closes a notice is as small as the notice',
    'NeumorphicChip with a sign is':
        'the faces in the chips are measured, not the chips',
  },
);
