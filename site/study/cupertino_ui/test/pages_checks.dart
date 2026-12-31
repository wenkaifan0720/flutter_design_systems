import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() => checkPages(
  design: 'cupertino_ui',
  app: (launch, repository) =>
      StintCupertino(launch: launch, repository: repository),
  loadFonts: loadSystemFont,
  roles: (width) => const {
    'the running time': (64, {200}),
    'a sum': (34, {500}),
    'a page': (28, {700}),
    'a part of a page, a figure': (22, {600, 700}),
    'a list, a week': (20, {600, 700}),
    'words, a question': (17, {400, 600}),
    'a second line, a key in a window': (15, {400, 600}),
    'small': (13, {400, 500, 600}),
    'hours in a chart': (11, {400}),
    'a tab': (10, {500}),
  },
);
