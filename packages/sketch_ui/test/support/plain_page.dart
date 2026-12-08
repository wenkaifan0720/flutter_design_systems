import 'package:sketch_ui/sketch_ui.dart';

/// A bare page around [body] on the look's paper: [body] takes at most the
/// page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: SketchTheme.of(context).colors.paper,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Sketch's page route for a `WidgetsApp`'s pages, as [SketchApp] makes
/// them: `WidgetsApp(pageRouteBuilder: sketchPages, ...)`.
PageRoute<T> sketchPages<T>(RouteSettings settings, WidgetBuilder builder) =>
    SketchPageRoute<T>(settings: settings, builder: builder);
