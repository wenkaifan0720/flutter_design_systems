/// Hears nothing outside a browser (browser_full_screen.dart).
library;

import 'package:flutter/foundation.dart';

/// Never calls [onLeft].
VoidCallback hearFullScreenLeft(VoidCallback onLeft) => () {};
