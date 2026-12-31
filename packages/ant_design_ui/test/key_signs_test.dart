@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart' show Tags;
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/key_signs.dart';

void main() {
  testKeySigns(
    app: (home) => AntApp(home: home),
    ownTypeface: (home) => AntApp(
      theme: AntThemeData.light(typeface: const RawTypeface(family: 'Mine')),
      home: home,
    ),
    parts: () => [const AntKbd('⌘')],
  );
}
