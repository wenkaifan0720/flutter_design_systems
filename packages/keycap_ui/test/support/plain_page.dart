import 'package:keycap_ui/keycap_ui.dart';

/// A bare page around [body] in the look's background: [body] takes at most
/// the page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: KeycapTheme.of(context).colors.background,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Keycap's page route for a `WidgetsApp`'s pages, as [KeycapApp] makes
/// them: `WidgetsApp(pageRouteBuilder: keycapPages, ...)`.
PageRoute<T> keycapPages<T>(RouteSettings settings, WidgetBuilder builder) =>
    KeycapPageRoute<T>(settings: settings, builder: builder);
