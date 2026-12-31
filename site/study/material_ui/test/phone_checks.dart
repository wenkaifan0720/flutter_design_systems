import 'package:material_ui/material_ui.dart' show FloatingActionButton;
import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/phone.dart';
import 'fonts.dart';

void main() {
  checkPhone(
    loadFonts: loadRoboto,
    talk: 'chat',
    keepsChanges: true,
    button: FloatingActionButton,
    app: (launch, repository) =>
        StintMaterial(launch: launch, repository: repository),
  );
}
