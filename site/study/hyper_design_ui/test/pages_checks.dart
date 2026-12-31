import 'package:hyper_design_ui/hyper_design_ui.dart' show hyperLoadFonts;
import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'hyper_design_ui',
  app: (launch, repository) =>
      StintHyperDesign(launch: launch, repository: repository),
  loadFonts: hyperLoadFonts,
  film: true,
  // The system's own sizes.
  roles: (width) => {
    'the timer': (width < 600 ? 92 : 124, const {300}),
    'a total': (46, const {400}),
    'a page\'s name': (26, const {400}),
    'a greeting, and a figure on a card': (20, const {600}),
    'a heading': (18, const {600}),
    'a name, a value and a button': (17, const {400, 500, 600}),
    'what one reads': (16.3, const {400, 600}),
    'a notice and its word': (15, const {400, 600}),
    'the name of a list, a choice and a chip': (14.3, const {400, 600}),
    'a second line': (13.8, const {400, 600}),
    // The time under a message is the quieter one.
    'a note': (11.5, const {400, 600}),
    if (width < 600) ...{
      'a stage with its count': (14, const {600}),
      'a place in the bar': (11, const {600}),
    } else
      'a place in the small bar': (15.3, const {600}),
  },
);
