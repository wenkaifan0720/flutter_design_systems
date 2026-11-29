import 'package:flutter/widgets.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

export 'package:lacquer_ui/lacquer_ui.dart' show lacquerLoadFonts;

Widget wrapLook(Brightness brightness, Widget child) {
  final theme = LacquerThemeData.of(brightness);
  return LacquerTheme(
    data: theme,
    child: ColoredBox(
      color: theme.colors.ground,
      child: DefaultTextStyle.merge(style: theme.textTheme.body, child: child),
    ),
  );
}
