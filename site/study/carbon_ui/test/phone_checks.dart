import 'package:carbon_ui/carbon_ui.dart' show carbonLoadFonts;
import 'package:stint_carbon/stint_carbon.dart';

import '../../stint_core/test/support/phone.dart';

void main() => checkPhone(
  talk: 'chat',
  keepsChanges: true,
  app: (launch, repository) =>
      StintCarbon(launch: launch, repository: repository),
  loadFonts: carbonLoadFonts,
);
