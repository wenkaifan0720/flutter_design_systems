import 'package:material_expressive_ui/material_expressive_ui.dart';

/// A bare page around [body] on the theme's surface: [body] takes at most the
/// page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: ExpressiveTheme.of(context).colors.surface,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Expressive's page route for a `WidgetsApp`'s pages, as [ExpressiveApp]
/// makes them: `WidgetsApp(pageRouteBuilder: expressivePages, ...)`.
PageRoute<T> expressivePages<T>(
  RouteSettings settings,
  WidgetBuilder builder,
) => ExpressivePageRoute<T>(settings: settings, builder: builder);
