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
/// [from] is the key of what it grows out of: a [GlassButton], a [GlassButtonGroup] or a [GlassSource]. [heights] are the heights it can rest at,
/// counted as in [GlassSheet.heights]; null makes it as high as what lies on it. [cardSize] is its size in the middle of a wide screen. [margin] is
/// how far it stays away from the sides. [barrierColor] lies over the page under it; null takes a black. [grabber] is whether a grabber shows at its
/// top; null shows one when it has several heights. [opaque] makes it opaque or glass at every height ([GlassSheet.opaque]). [anchorPoint] chooses the half of a folding screen it stands in ([GlassSheet.anchorPoint]). [grouped] is whether what lies on it is an inset grouped list. [brightness] is light or dark
/// glass; the platform's when null.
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
  Offset? anchorPoint,
  bool? dismissible,
  bool? grabber,
  bool? opaque,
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
        anchorPoint: anchorPoint,
        dismissible: dismissible,
        grabber: grabber,
        opaque: opaque,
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
