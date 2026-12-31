import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: loadStintFluent2Fonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintFluent2Design(launch: launch, repository: repository),
  );
}
