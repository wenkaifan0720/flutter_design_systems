import 'package:flutter/widgets.dart';
import 'package:sketch_ui/sketch_ui.dart';

export 'package:sketch_ui/sketch_ui.dart' show sketchLoadFonts;

Widget wrapLook(Brightness brightness, Widget child) {
  final theme = SketchThemeData.of(brightness);
  return SketchTheme(
    data: theme,
    child: ColoredBox(
      color: theme.colors.paper,
      child: DefaultTextStyle.merge(style: theme.textTheme.body, child: child),
    ),
  );
}
