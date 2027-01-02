/// A Flutter design system in the neo-brutalist style: square corners, hard
/// shadows and flat colours.
library;

// ui_core's types a page gives the parts, so that it needs no other import.
export 'package:ui_core/ui_core.dart'
    show
        DefaultRawWidgetsLocalizations,
        RawBranchBackBehavior,
        RawButton,
        RawButtonRole,
        RawCarouselController,
        RawCorner,
        RawCorners,
        RawDataTableController,
        RawForm,
        RawListController,
        RawMotion,
        RawMotionMode,
        RawMotionScope,
        RawNamedPalette,
        RawPopoverSide,
        RawRadioGroupTraversal,
        RawSliverList,
        RawStyle,
        RawTapTargetScope,
        RawTapTargets,
        RawTextField,
        RawToastController,
        RawTypeface,
        RawWidgetsLocalizations;

export 'brutal/actions.dart';
export 'brutal/animated_rows.dart';
export 'brutal/app.dart';
export 'brutal/arriving_text.dart';
export 'brutal/block.dart';
export 'brutal/board.dart';
export 'brutal/button.dart' hide brutalHasFace;
export 'brutal/charts.dart';
export 'brutal/chat.dart';
export 'brutal/choices.dart';
export 'brutal/chrome_metrics.dart';
export 'brutal/code_block.dart';
export 'brutal/collections.dart';
export 'brutal/confirm.dart';
export 'brutal/contents.dart';
export 'brutal/counter.dart';
export 'brutal/date_time_picker.dart';
export 'brutal/device.dart';
export 'brutal/dial_picker.dart';
export 'brutal/display.dart';
export 'brutal/entry.dart';
export 'brutal/feedback.dart';
export 'brutal/follow_end.dart';
export 'brutal/fonts.dart';
export 'brutal/gauge.dart';
export 'brutal/heatmap.dart';
export 'brutal/image_viewer.dart';
export 'brutal/lists.dart';
export 'brutal/localizations.dart';
export 'brutal/mentions.dart';
export 'brutal/menu.dart';
export 'brutal/navigation.dart';
export 'brutal/options.dart' hide brutalFocusBar;
export 'brutal/overlays.dart';
export 'brutal/palette_swatch.dart';
export 'brutal/pickers.dart';
export 'brutal/popovers.dart';
export 'brutal/ruler_picker.dart';
export 'brutal/scatter.dart';
export 'brutal/select.dart';
export 'brutal/selection.dart';
export 'brutal/sound_bars.dart';
export 'brutal/stat.dart';
export 'brutal/surface.dart' hide BrutalInsetFocusPainter;
export 'brutal/swap.dart';
export 'brutal/text_field.dart';
export 'brutal/text_selection.dart';
export 'brutal/theme.dart';
export 'brutal/wayfinding.dart';
export 'brutal/work_mark.dart';
