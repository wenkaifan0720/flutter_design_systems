import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  design: 'material_expressive_ui',
  app: (launch, repository) =>
      StintMaterialExpressive(launch: launch, repository: repository),
  loadFonts: expressiveLoadFonts,
  switchesUnless: const {
    '" of the switch moves':
        'a button of a group grows under a press and its neighbours give way',
  },
  roles: (width) => {
    'the running time': const (45, {500}),
    'a sum': const (36, {500}),
    'a page': (width < 600 ? 28 : 32, const {500}),
    'a sheet, a figure': const (24, {500}),
    'a part of a page': const (22, {400, 500}),
    'words, a question': const (16, {400, 500, 700}),
    'a second line, a key': const (14, {400, 500, 600, 700}),
    'small': const (12, {500, 700}),
    'the time of a message': const (11, {500}),
  },
);
