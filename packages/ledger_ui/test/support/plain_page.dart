import 'package:ledger_ui/ledger_ui.dart';

/// A bare page around [body] in the look's background: [body] takes at most
/// the page's size, from the top left.
Widget plainPage(Widget body) => Builder(
  builder: (context) => ColoredBox(
    color: context.ledgerTheme.background,
    child: Align(alignment: Alignment.topLeft, child: body),
  ),
);

/// Ledger's page route for a `WidgetsApp`'s pages, as [LedgerApp] makes
/// them: `WidgetsApp(pageRouteBuilder: ledgerPages, ...)`.
PageRoute<T> ledgerPages<T>(RouteSettings settings, WidgetBuilder builder) =>
    LedgerPageRoute<T>(settings: settings, builder: builder);
