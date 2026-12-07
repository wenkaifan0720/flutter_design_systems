// A face's one-line label, centred by its capitals (ui_core's RawCapCenter).
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Manrope's cap height over its em (1440 / 2000): the look's label typeface.
const double neumorphicCapHeight = 0.720;

/// [label], one line of text on a surface, drawn with its capitals on its box's middle: whatever centres the box (a
/// surface's alignment, a row's cross axis) then centres the capitals. The look wraps each surface's label once, here and
/// nowhere in page code; never an icon.
Widget neumorphicLabel(Widget label) =>
    RawCapCenter(capHeightFactor: neumorphicCapHeight, child: label);
