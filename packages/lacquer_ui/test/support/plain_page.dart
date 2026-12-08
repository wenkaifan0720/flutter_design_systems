import 'package:lacquer_ui/lacquer_ui.dart';

/// A bare page around [body] in the look's background: [body] takes at most
/// the page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: context.lacquerTheme.colors.background,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Lacquer's page route for a `WidgetsApp`'s pages, as [LacquerApp] makes
/// them: `WidgetsApp(pageRouteBuilder: lacquerPages, ...)`.
PageRoute<T> lacquerPages<T>(RouteSettings settings, WidgetBuilder builder) =>
    LacquerPageRoute<T>(settings: settings, builder: builder);
