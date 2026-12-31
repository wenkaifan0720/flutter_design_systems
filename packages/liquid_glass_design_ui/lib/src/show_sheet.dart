import 'package:flutter/widgets.dart';

import 'over_all.dart' show navigatorOver;
import 'sheet.dart';
import 'stay_route.dart';

/// Brings a [GlassSheet] up over the page, with what [builder] makes on it, and hands back what it was closed with.
///
/// What lies on it closes it with `Navigator.pop(context, answer)`. A tap beside it, a pull, Escape and the system's back close it with null,
/// unless [dismissible] is false: then only a pop does. With a Mac's sizes a click beside it does so only if [dismissible] is true
/// ([GlassSheet.dismissible]). For a sheet that belongs to the page's own state, or beside which the page can still
/// be used ([GlassSheet.undimmedUpTo]), put a [GlassSheet] round the page.
///
/// It is laid in the [Navigator] of [context], or in the outermost one where that is in a [Navigator] under a tab bar or the like.
///
/// ```dart
/// final colour = await showGlassSheet<Color>(
///   context,
///   semanticLabel: 'Colour',
///   builder: (context) => Colours(onChosen: (colour) => Navigator.pop(context, colour)),
/// );
/// ```
Future<T?> showGlassSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Key? from,
  List<double>? heights,
  Size cardSize = const Size(580, 660),
  double margin = 8,
  Color? barrierColor,
  bool? dismissible,
  bool? grabber,
  bool grouped = false,
  String? semanticLabel,
  Brightness? brightness,
}) {
  final (navigator, look) = navigatorOver(context);
  return navigator.push(
    StayRoute<T>(
      look: look,
      builder: (open, onOpenChanged) => GlassSheet(
        open: open,
        onOpenChanged: onOpenChanged,
        from: from,
        heights: heights,
        cardSize: cardSize,
        margin: margin,
        barrierColor: barrierColor,
        dismissible: dismissible,
        grabber: grabber,
        grouped: grouped,
        semanticLabel: semanticLabel,
        brightness: brightness,
        content: builder,
        child: const SizedBox.expand(),
      ),
      dismissible: dismissible ?? true,
    ),
  );
}
