import 'package:studio_ui/studio_ui.dart';

/// A bare page around [body] on the look's panel: [body] takes at most the
/// page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: StudioTheme.of(context).colors.panel,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Studio's page route for a `WidgetsApp`'s pages, as [StudioApp] makes
/// them: `WidgetsApp(pageRouteBuilder: studioPages, ...)`.
PageRoute<T> studioPages<T>(RouteSettings settings, WidgetBuilder builder) =>
    StudioPageRoute<T>(settings: settings, builder: builder);
