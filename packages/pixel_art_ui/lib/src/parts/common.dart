import 'package:flutter/widgets.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../theme/materials.dart';

/// A key's state from a part's widget states.
PixelKeyState pixelKeyState(Set<WidgetState> states, {bool latched = false}) {
  if (states.contains(WidgetState.disabled)) return PixelKeyState.disabled;
  if (states.contains(WidgetState.pressed)) return PixelKeyState.pressed;
  if (latched || states.contains(WidgetState.selected)) {
    return PixelKeyState.latched;
  }
  if (states.contains(WidgetState.hovered)) return PixelKeyState.hover;
  return PixelKeyState.rest;
}

/// A part's words: [child] set in [style] and [color] in device pixels, on
/// one line unless [maxLines] says otherwise.
Widget pixelLabel(
  Widget child, {
  required TextStyle style,
  required Color color,
  int? maxLines = 1,
  AlignmentGeometry alignment = AlignmentDirectional.centerStart,
}) => PixelDeviceBox(
  alignment: alignment,
  style: style,
  child: DefaultTextStyle.merge(
    style: style.copyWith(color: color),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    child: child,
  ),
);

/// A gap of [n] art pixels across.
class PixelGapX extends StatelessWidget {
  /// [n] art pixels.
  const PixelGapX(this.n, {super.key});

  /// The art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: PixelGrid.of(context).art(n));
}

/// A gap of [n] art pixels down.
class PixelGapY extends StatelessWidget {
  /// [n] art pixels.
  const PixelGapY(this.n, {super.key});

  /// The art pixels.
  final int n;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: PixelGrid.of(context).art(n));
}
