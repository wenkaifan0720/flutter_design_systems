/// Where Clay's corners are plain round ones.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Whether Clay's corners are plain round ones instead of easing into the
/// sides: in a web build without WebAssembly. Its engine draws a picture of
/// every eased outline it clips to or fills, again in each frame of a scroll.
/// Apps and WebAssembly builds keep the eased corner. A test may say so.
bool clayPlainCorners = kIsWeb && !kIsWasm;

/// Clay's own corner as a border, one radius or each corner its own: a rounded
/// superellipse, or a rounded rectangle where corners are plain
/// ([clayPlainCorners]).
OutlinedBorder clayCornerBorder(BorderRadiusGeometry corners) =>
    clayPlainCorners
    ? RoundedRectangleBorder(borderRadius: corners)
    : RoundedSuperellipseBorder(borderRadius: corners);
