// What the tests share: a host app.
import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// [child] in a Polariscope app, centred, at [textScale], right to left
/// when [rtl], still when [reduce].
Widget host(
  Widget child, {
  double textScale = 1,
  bool reduce = false,
  bool rtl = false,
  bool day = false,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQueryData.fromView(View.of(context)).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduce,
    ),
    child: PolariscopeApp(
      brightness: day ? Brightness.light : Brightness.dark,
      home: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Center(child: child),
      ),
    ),
  ),
);
