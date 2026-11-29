import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/widgets.dart';

export 'package:cyberdeck_ui/cyberdeck_ui.dart' show cyberdeckLoadFonts;

Widget wrapLook(Brightness brightness, Widget child) {
  final theme = CyberdeckThemeData.of(brightness);
  return CyberdeckTheme(
    data: theme,
    child: ColoredBox(
      color: theme.colors.ground,
      child: DefaultTextStyle.merge(style: theme.textTheme.body, child: child),
    ),
  );
}
