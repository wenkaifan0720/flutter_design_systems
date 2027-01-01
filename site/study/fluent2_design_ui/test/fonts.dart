import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/ready.dart';

/// The fonts of this edition. Fluent's designs for phones and for Windows have
/// the system's own, which a test hasn't got.
Future<void> loadFonts() async {
  await loadStintFluent2Fonts();
  await loadRobotoAs([
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
    'Roboto',
    'Segoe UI Variable Small',
    'Segoe UI Variable Text',
    'Segoe UI Variable Display',
  ]);
}
