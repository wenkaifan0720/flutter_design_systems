/// A framed group's cells cut to the frame's outline under a shaped theme.
library;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [child], a group framed by [brutalFrame] with its rule drawn over it, cut
/// to the frame's outline when [shape] (the group's style's outline) or the
/// theme gives the frame one ([brutalClip]), so its cells' fills (a chosen
/// segment, a highlighted row) take the frame's corners; a square frame leaves it
/// as it stands.
Widget brutalShapedClip(
  BrutalThemeData theme,
  Widget child, {
  OutlinedBorder? shape,
}) => (shape ?? theme.shape) == null
    ? child
    : brutalClip(theme, shape: shape, child: child);
