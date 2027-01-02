/// Streamline: Flutter components in the chrome of the 1930s to 1950s. Polished
/// chrome round enamel panels, buttons of glossy plastic that go down when
/// pressed, and a warm light behind them that shows the focus. Light mode is
/// cream and silver, dark mode navy and brass. This is the only library an app
/// imports.
///
/// ```dart
/// import 'package:streamline_ui/streamline_ui.dart';
///
/// void main() => runApp(
///   StreamlineApp(
///     theme: StreamlineThemeData.light(),
///     darkTheme: StreamlineThemeData.dark(),
///     home: const Home(),
///   ),
/// );
/// ```
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';
// ui_core's types a page gives the parts, so that it needs no other import.
export 'package:ui_core/ui_core.dart'
    show
        DefaultRawWidgetsLocalizations,
        RawButton,
        RawButtonRole,
        RawListController,
        RawOtpController,
        RawOverlayAnchor,
        RawPopoverAlign,
        RawPopoverSide,
        RawSheetEdge,
        RawSliverList,
        RawTapTargetScope,
        RawTapTargets,
        RawToastController,
        RawWidgetsLocalizations;

export 'src/app.dart' show StreamlineApp, StreamlineHost, StreamlinePageRoute;
export 'src/icons.dart'
    show StreamlineIcon, StreamlineIconData, StreamlineIcons, streamlineGlyphs;
export 'src/material/canvas.dart';
export 'src/material/ink.dart' show StreamlinePaint;
export 'src/parts/actions.dart';
export 'src/parts/board.dart';
export 'src/parts/button.dart' hide streamlineHasFace;
export 'src/parts/card.dart';
export 'src/parts/charts.dart';
export 'src/parts/chat.dart';
export 'src/parts/choices.dart';
export 'src/parts/collections.dart';
export 'src/parts/common.dart' show StreamlineSeat;
export 'src/parts/color_picker.dart';
export 'src/parts/confirm.dart';
export 'src/parts/contents.dart';
export 'src/parts/date_fields.dart';
export 'src/parts/dates.dart' hide CalendarFace;
export 'src/parts/display.dart';
export 'src/parts/donut.dart';
export 'src/parts/entries.dart' hide FieldPane, FieldWindow, FocusWithin;
export 'src/parts/field.dart'
    show StreamlineField, StreamlineTextField, streamlineFieldSpacing;
export 'src/parts/fields.dart';
export 'src/parts/gauge.dart';
export 'src/parts/groups.dart';
export 'src/parts/heatmap.dart';
export 'src/parts/image_viewer.dart';
export 'src/parts/inputs.dart';
export 'src/parts/lists.dart';
export 'src/parts/mentions.dart';
export 'src/parts/menus.dart' hide DropKey, ListKey;
export 'src/parts/navigation.dart';
export 'src/parts/overlays.dart';
export 'src/parts/panels.dart';
export 'src/parts/pickers.dart' hide ReadingWindow;
export 'src/parts/readout.dart';
export 'src/parts/slider.dart';
export 'src/parts/status.dart' hide toneColors, toneIcon;
export 'src/parts/timeline.dart';
export 'src/parts/toast.dart';
export 'src/theme/colors.dart';
export 'src/theme/effects.dart';
export 'src/theme/fonts.dart';
export 'src/theme/merge.dart';
export 'src/theme/motion.dart';
export 'src/theme/style.dart';
export 'src/theme/theme.dart' hide streamlinePartTheme, streamlineThemesFrom;
export 'src/parts/animated_rows.dart';
export 'src/parts/arriving_text.dart';
export 'src/parts/code_block.dart';
export 'src/parts/counter.dart';
export 'src/parts/follow_end.dart';
export 'src/parts/sound_bars.dart';
export 'src/parts/swap.dart';
export 'src/parts/work_mark.dart';
export 'src/theme/device.dart';
