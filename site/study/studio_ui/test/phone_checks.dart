import 'package:stint_studio/stint_studio.dart';
import 'package:studio_ui/studio_ui.dart' show studioLoadFonts;

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: studioLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintStudio(launch: launch, repository: repository),
  );
}
