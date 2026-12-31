import 'package:stint_gloss/fonts.dart';
import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: loadGlossSiteFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintGloss(launch: launch, repository: repository),
  );
}
