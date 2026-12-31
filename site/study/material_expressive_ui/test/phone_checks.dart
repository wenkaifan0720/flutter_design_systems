import 'package:material_expressive_ui/material_expressive_ui.dart'
    show expressiveLoadFonts;
import 'package:stint_material_expressive/stint_material_expressive.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: expressiveLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintMaterialExpressive(launch: launch, repository: repository),
  );
}
