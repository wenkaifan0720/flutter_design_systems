import 'package:cyberdeck_ui/cyberdeck_ui.dart' show cyberdeckLoadFonts;
import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/phone.dart';

void main() => checkPhone(
  talk: 'chat',
  keepsChanges: true,
  app: (launch, repository) =>
      StintCyberdeck(launch: launch, repository: repository),
  loadFonts: cyberdeckLoadFonts,
);
