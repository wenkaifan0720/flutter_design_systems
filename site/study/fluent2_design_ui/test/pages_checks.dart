import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() => checkPages(
  design: 'fluent2_design_ui',
  app: (launch, repository) =>
      StintFluent2Design(launch: launch, repository: repository),
  loadFonts: loadFonts,
  sizesUnless: const {
    'between "The new names stay" and "Undo"':
        "on a phone Fluent's toast runs from gutter to gutter",
    'beside the middle of the page':
        "on a desktop Fluent's toasts stand at the window's bottom end",
    'beside "Projects" of 20': "a page's views stand in the line of its name",
    'beside "Time" of 20': "a page's views stand in the line of its name",
  },
  fold: 'Collapse navigation',
  // Under 1000 the tests are on Android, where Fluent's design for phones has
  // these sizes.
  roles: (width) => {
    if (width < 1000) ...const {
      'the running time, a sum': (34, {400}),
      'a page on a phone': (24, {700}),
      'a page, a sheet': (20, {500}),
      'words, a question': (16, {400, 600}),
      'a key, a view': (14, {400, 500}),
      'a second line': (13, {400, 500}),
      'small': (12, {400, 500}),
    } else ...const {
      'the running time': (40, {600}),
      'a sum': (32, {600}),
      'a page': (20, {600}),
      'a part of a page': (16, {600}),
      'words, a question, a key': (14, {400, 600}),
      'a second line, small': (12, {400, 600}),
      'a count on a tab': (10, {600}),
    },
  },
);
