import 'package:one_design_ui/one_design_ui.dart' show oneLoadFonts;
import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/phone.dart';

void main() => checkPhone(
  talk: 'chat',
  keepsChanges: true,
  app: (launch, repository) =>
      StintOneDesign(launch: launch, repository: repository),
  loadFonts: oneLoadFonts,
);
