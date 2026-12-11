/// Pixel's building blocks: the art grid and everything drawn on it, for
/// parts of an app's own in Pixel's hand.
///
/// ```dart
/// import 'package:pixel_art_ui/pixel_art_parts.dart';
/// ```
library;

export 'package:ui_core/ui_core.dart';

export 'src/grid/canvas.dart';
export 'src/grid/device_box.dart' show PixelDeviceBox, PixelText;
export 'src/grid/grid.dart';
export 'src/grid/motion.dart';
export 'src/grid/scroll.dart';
export 'src/grid/shape.dart';
export 'src/icons/icons.dart';
export 'src/parts/common.dart' show PixelGapX, PixelGapY;
export 'src/theme/materials.dart';
export 'src/parts/choices.dart' show PixelSwitchFace;
export 'src/parts/dialog.dart' show PixelScrim, PixelUnroll, PixelUnrollFrame;
export 'src/parts/tabs.dart' show PixelTabSurface;
