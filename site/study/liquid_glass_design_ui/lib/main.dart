import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show BrowserContextMenu;
import 'package:flutter/widgets.dart';
import 'package:stint_core/stint_core.dart';

import 'stint_liquid_glass_design.dart' deferred as study;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final launch = StintLaunch.fromUri(Uri.base);
  if (launch.semantics) WidgetsBinding.instance.ensureSemantics();
  // In a browser a secondary click is the page's: it opens the parts' own menus, not the browser's.
  if (kIsWeb) await BrowserContextMenu.disableContextMenu();
  await study.loadLibrary();
  runApp(await study.openStintLiquidGlassDesign(launch));
}
