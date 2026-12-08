import 'package:terminal_ui/terminal_ui.dart';

/// A bare page around [body] on the look's background: [body] takes at most
/// the page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: TermTheme.of(context).background,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Terminal's page route for a `WidgetsApp`'s pages, as [TermApp] makes
/// them: `WidgetsApp(pageRouteBuilder: termPages, ...)`.
PageRoute<T> termPages<T>(RouteSettings settings, WidgetBuilder builder) =>
    TermPageRoute<T>(settings: settings, builder: builder);
