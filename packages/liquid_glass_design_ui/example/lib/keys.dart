import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Whether the gallery runs on a system of Apple's.
bool get onApple =>
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// [key] with the system's own modifier: Command on Apple's systems, Control
/// elsewhere.
SingleActivator commandWith(LogicalKeyboardKey key, {bool shift = false}) =>
    SingleActivator(key, meta: onApple, control: !onApple, shift: shift);
