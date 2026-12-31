import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/pages.dart';
import 'fonts.dart';

void main() => checkPages(
  design: 'material_ui',
  app: (launch, repository) =>
      StintMaterial(launch: launch, repository: repository),
  loadFonts: loadRoboto,
  roles: (width) => const {
    'the running time': (36, {400}),
    'a sheet, a figure': (24, {400}),
    'a page, a part of it': (22, {400}),
    'words, a question': (16, {400, 500}),
    'a second line, a key': (14, {400, 500, 600}),
    'small': (12, {500}),
    'a count on a sign': (11, {500}),
  },
);
