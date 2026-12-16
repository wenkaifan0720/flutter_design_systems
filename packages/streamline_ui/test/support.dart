// What the tests share: a host app.
import 'package:streamline_ui/streamline_ui.dart';

/// [child] in a Streamline app, centred, at [textScale], right to left
/// when [rtl], still when [reduce], by Space night when [night].
Widget host(
  Widget child, {
  double textScale = 1,
  bool reduce = false,
  bool rtl = false,
  bool night = false,
  StreamlineEffects? effects,
  Locale? locale,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQueryData.fromView(View.of(context)).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduce,
    ),
    child: StreamlineApp(
      brightness: night ? Brightness.dark : Brightness.light,
      effects: effects,
      locale: locale,
      supportedLocales: [?locale, const Locale('en', 'US')],
      home: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Center(child: child),
      ),
    ),
  ),
);
