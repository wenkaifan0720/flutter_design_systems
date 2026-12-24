/// Which engine draws the page.
library;

import 'package:flutter/foundation.dart';

/// Whether this is a web build without WebAssembly: its engine draws a picture
/// of every outline it clips to or fills that is no plain round box, again in
/// each frame of a scroll. A test may say so.
bool frostedWithoutWasm = kIsWeb && !kIsWasm;
