/// Tells a key of a real keyboard from one of a phone's on-screen keyboard.
/// Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Whether a key was pressed on a real keyboard.
///
/// An iPhone's own keyboard sends no keys to an app; an Android phone's may,
/// while it is up. In a phone's browser the two can't be told apart.
bool hasRealKeys(BuildContext context) => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => !kIsWeb,
  TargetPlatform.android => !kIsWeb && View.of(context).viewInsets.bottom == 0,
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux ||
  TargetPlatform.fuchsia => true,
};
