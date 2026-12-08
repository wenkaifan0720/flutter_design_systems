import 'package:minimal_ui/minimal_ui.dart';

import 'plain_page.dart';

/// [child] on a page that scrolls, 18 px in, under a MinimalHost that stands
/// above the Navigator, as an app mounts it, so overlays (a menu, a
/// calendar, a sheet) read the same tokens as the page.
Widget scrollingHost(Widget child) => MinimalApp(
  light: MinimalThemeData.standard(Brightness.light),
  dark: MinimalThemeData.standard(Brightness.dark),
  brightness: Brightness.light,
  home: plainPage(
    SingleChildScrollView(padding: const EdgeInsets.all(18), child: child),
  ),
);
