import 'package:stint_material/stint_material.dart';

import '../../stint_core/test/support/phone.dart';
import 'fonts.dart';

void main() {
  checkPhone(
    loadFonts: loadRoboto,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintMaterial(launch: launch, repository: repository),
  );
}
