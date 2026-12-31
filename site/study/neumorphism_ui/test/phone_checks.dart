import 'package:neumorphism_ui/neumorphism_ui.dart' show neumorphicLoadFonts;
import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: neumorphicLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintNeumorphism(launch: launch, repository: repository),
  );
}
