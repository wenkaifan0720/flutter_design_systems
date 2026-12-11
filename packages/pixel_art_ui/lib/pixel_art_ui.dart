/// Flutter controls drawn as pixel art: one chunky grid snapped to the
/// device's pixels, stepped corners, hard bevels, dithered light, pixel fonts
/// and icons.
///
/// ```dart
/// import 'package:pixel_art_ui/pixel_art_ui.dart';
///
/// void main() => runApp(const PixelApp(home: Today()));
/// ```
library;

export 'package:flutter/widgets.dart';

export 'pixel_art_parts.dart';
export 'src/app.dart';
export 'src/parts/actions.dart';
export 'src/parts/button.dart';
export 'src/parts/focus.dart';
export 'src/parts/choices.dart' hide PixelSwitchFace;
export 'src/parts/containers.dart';
export 'src/parts/dialog.dart' show PixelDialog, showPixelDialog;
export 'src/parts/progress.dart';
export 'src/parts/select.dart';
export 'src/parts/slider.dart';
export 'src/parts/tabs.dart' hide PixelTabSurface;
export 'src/parts/text_field.dart';
export 'src/parts/toast.dart' show PixelToaster, showPixelToast;
export 'src/theme/colors.dart';
export 'src/theme/fonts.dart';
export 'src/theme/text_theme.dart';
export 'src/theme/theme.dart';
