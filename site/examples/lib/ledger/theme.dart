import 'package:ledger_ui/ledger_ui.dart';
import 'package:stint_ledger/design/theme.dart';
export 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  final theme = siteTheme(preset, palette, brightness);
  return LedgerApp(
    currency: 'USD',
    theme: theme,
    darkTheme: theme,
    brightness: brightness,
    navigatorKey: navigator,
    builder: builder,
    home: home,
    debugShowCheckedModeBanner: false,
  );
}
