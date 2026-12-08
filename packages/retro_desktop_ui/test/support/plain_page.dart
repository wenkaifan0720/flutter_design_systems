import 'package:retro_desktop_ui/retro_desktop_ui.dart';

/// A bare page around [body] on the window's platinum: [body] takes at most
/// the page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: RetroDesktopTheme.of(context).colors.platinum,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Retro Desktop's page route for a `WidgetsApp`'s pages, as
/// [RetroDesktopApp] makes them: `WidgetsApp(pageRouteBuilder: retroDesktopPages, ...)`.
PageRoute<T> retroDesktopPages<T>(
  RouteSettings settings,
  WidgetBuilder builder,
) => RetroDesktopPageRoute<T>(settings: settings, builder: builder);
