import 'package:minimal_ui/minimal_ui.dart';

import 'plain_page.dart';

/// [child] on a full-bleed page [width] wide at [scale], read [direction].
Widget directionalPage(
  Widget child, {
  double width = 390,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: minimalPages,
  builder: (context, navigator) => MinimalHost(
    light: MinimalThemeData.standard(Brightness.light),
    dark: MinimalThemeData.standard(Brightness.dark),
    brightness: Brightness.light,
    child: MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Directionality(textDirection: direction, child: navigator!),
    ),
  ),
  home: MinimalScaffold(
    padding: EdgeInsets.zero,
    body: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(width: width, child: child),
    ),
  ),
);
