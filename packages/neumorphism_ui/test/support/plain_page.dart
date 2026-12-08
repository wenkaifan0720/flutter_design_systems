import 'package:neumorphism_ui/neumorphism_ui.dart';

/// A bare page around [body] on the look's wall: [body] takes at most the
/// page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: context.neumorphicTheme.colors.background,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Neumorphism's page route for a `WidgetsApp`'s pages, as [NeumorphicApp]
/// makes them: `WidgetsApp(pageRouteBuilder: neumorphicPages, ...)`.
PageRoute<T> neumorphicPages<T>(
  RouteSettings settings,
  WidgetBuilder builder,
) => NeumorphicPageRoute<T>(settings: settings, builder: builder);
