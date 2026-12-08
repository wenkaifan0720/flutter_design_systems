import 'package:minimal_ui/minimal_ui.dart';

/// A bare page around [body] in the look's background: [body] takes at most
/// the page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: context.minimalTheme.background,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Minimal's page route for a `WidgetsApp`'s pages, as [MinimalApp] makes
/// them: `WidgetsApp(pageRouteBuilder: minimalPages, ...)`.
PageRoute<T> minimalPages<T>(RouteSettings settings, WidgetBuilder builder) =>
    MinimalPageRoute<T>(settings: settings, builder: builder);
