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
// ui_core's types a page gives the parts, so that it needs no other import.
export 'package:ui_core/ui_core.dart'
    show
        DefaultRawWidgetsLocalizations,
        RawBranchBackBehavior,
        RawButton,
        RawButtonRole,
        RawForm,
        RawListController,
        RawOtpController,
        RawPopoverAlign,
        RawSliverList,
        RawTapTargetScope,
        RawTapTargets,
        RawTextField,
        RawToastController,
        RawWidgetsLocalizations;

export 'src/app.dart';
export 'src/grid/canvas.dart';
export 'src/grid/device_box.dart' show PixelDeviceBox, PixelText;
export 'src/grid/grid.dart';
export 'src/grid/motion.dart';
export 'src/grid/scroll.dart';
export 'src/grid/shape.dart';
export 'src/icons/icons.dart';
export 'src/parts/actions.dart';
export 'src/parts/animated_rows.dart';
export 'src/parts/arriving_text.dart';
export 'src/parts/board.dart';
export 'src/parts/button.dart' hide pixelHasFace;
export 'src/parts/charts.dart' hide pixelSeriesRamps;
export 'src/parts/chat.dart';
export 'src/parts/choices.dart';
export 'src/parts/code_block.dart';
export 'src/parts/collections.dart';
export 'src/parts/common.dart' show PixelGapX, PixelGapY;
export 'src/parts/confirm.dart';
export 'src/parts/containers.dart';
export 'src/parts/contents.dart';
export 'src/parts/counter.dart';
export 'src/parts/dates.dart';
export 'src/parts/dialog.dart'
    show
        PixelDialog,
        PixelScrim,
        PixelUnroll,
        PixelUnrollFrame,
        showPixelDialog;
export 'src/parts/display.dart';
export 'src/parts/editing.dart'
    show PixelTextContextMenu, PixelTextMagnifier, PixelTextSelectionControls;
export 'src/parts/feedback.dart';
export 'src/parts/field.dart';
export 'src/parts/focus.dart';
export 'src/parts/follow_end.dart';
export 'src/parts/image_viewer.dart';
export 'src/parts/inputs.dart';
export 'src/parts/localizations.dart';
export 'src/parts/mentions.dart';
export 'src/parts/navigation.dart';
export 'src/parts/overlays.dart';
export 'src/parts/pickers.dart';
export 'src/parts/progress.dart';
export 'src/parts/select.dart';
export 'src/parts/slider.dart';
export 'src/parts/sliders.dart';
export 'src/parts/sound_bars.dart';
export 'src/parts/swap.dart';
export 'src/parts/tabs.dart';
export 'src/parts/text_field.dart';
export 'src/parts/toast.dart' show PixelToaster, showPixelToast;
export 'src/parts/work_mark.dart';
export 'src/theme/colors.dart';
export 'src/theme/fonts.dart';
export 'src/theme/materials.dart';
export 'src/theme/style.dart';
export 'src/theme/text_theme.dart';
export 'src/theme/theme.dart';
