import 'package:minimal_ui/minimal_ui.dart';

import 'plain_page.dart';

/// [child] centred on a page under a MinimalHost at [brightness]. The host
/// stands above the Navigator, as an app mounts it, so overlays (a dialog, a
/// toast) read the same tokens as the page.
Widget centredHost(Widget child, {Brightness brightness = Brightness.light}) =>
    MinimalApp(
      light: MinimalThemeData.standard(Brightness.light),
      dark: MinimalThemeData.standard(Brightness.dark),
      brightness: brightness,
      home: plainPage(Center(child: child)),
    );
