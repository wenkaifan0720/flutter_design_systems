// Every page of Liquid Glass and what opens over it, asked what the other design
// systems' own tests ask of theirs: it fits, no word is broken or in English, every
// control is reached.
import 'package:stint_liquid_glass_design/design/theme.dart' show siteStyles;

import '../../study/liquid_glass_design_ui/test/support/stint.dart';
import '../../study/stint_core/test/support/walk.dart';
import 'looks.dart';

void main() {
  if (!looks.contains('liquid_glass')) return;
  checkWalk(
    app: stintPlain,
    loadFonts: loadFaces,
    design: 'liquid_glass_design_ui',
    styles: siteStyles.keys.toList(),
    anew: true,
  );
}
