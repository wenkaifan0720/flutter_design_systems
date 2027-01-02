/// Hologram: Flutter components that look like projected light. Every component is drawn in one colour that shines up
/// from its bottom edge, with bright borders, fine scan lines and clear text, in light and dark mode.
///
/// ```dart
/// import 'package:hologram_ui/hologram_ui.dart';
///
/// void main() => runApp(const HologramApp(home: Today()));
/// ```
library;

export 'package:flutter/widgets.dart';
// The ui_core types Hologram's parts take, so that an app builds on this
// one import.
export 'package:ui_core/ui_core.dart'
    show
        DefaultRawWidgetsLocalizations,
        RawBranchBackBehavior,
        RawButton,
        RawButtonRole,
        RawChatMessage,
        RawGlyph,
        RawGlyphs,
        RawListController,
        RawMenuEntry,
        RawMotion,
        RawMotionMode,
        RawMotionScope,
        RawNavigationDetails,
        RawNavigationMode,
        RawNavigationModeForWidth,
        RawOtpController,
        RawOverlayAnchor,
        RawPopoverAlign,
        RawPopoverSide,
        RawSheetEdge,
        RawSliverList,
        RawSortDirection,
        RawStyle,
        RawSwipeActionsController,
        RawTapTargetScope,
        RawTapTargets,
        RawTextSelectionMenuDetails,
        RawThemeExtensions,
        RawToastController,
        RawToolbarOverflowBuilder,
        RawTypeface,
        RawWidgetsLocalizations;

export 'src/app.dart';
export 'src/material/light.dart';
export 'src/material/program.dart' show HologramProgram, warmUpHologram;
export 'src/material/surface.dart' show HologramSurface, RenderHologramSurface;
export 'src/parts/actions.dart';
export 'src/parts/button.dart';
export 'src/parts/charts.dart';
export 'src/parts/choices.dart';
export 'src/parts/collections.dart';
export 'src/parts/commands.dart';
export 'src/parts/common.dart' show HologramLabel;
export 'src/parts/containers.dart';
export 'src/parts/contents.dart';
export 'src/parts/data.dart';
export 'src/parts/dates.dart';
export 'src/parts/pickers.dart';
export 'src/parts/values.dart';
export 'src/parts/dialog.dart';
export 'src/parts/display.dart';
export 'src/parts/editing.dart';
export 'src/parts/feedback.dart';
export 'src/parts/forms.dart';
export 'src/parts/inputs.dart';
export 'src/parts/localizations.dart';
export 'src/parts/menu.dart';
export 'src/parts/navigation.dart';
export 'src/parts/overlays.dart';
export 'src/parts/progress.dart';
export 'src/parts/slider.dart';
export 'src/parts/tabs.dart';
export 'src/parts/text_field.dart';
export 'src/parts/toast.dart';
export 'src/parts/wayfinding.dart';
export 'src/theme/colors.dart';
export 'src/theme/effects.dart';
export 'src/theme/merge.dart';
export 'src/theme/oklch.dart' show hologramOklch;
export 'src/theme/text_theme.dart';
export 'src/theme/theme.dart';
export 'src/parts/animated_rows.dart';
export 'src/parts/arriving_text.dart';
export 'src/parts/board.dart';
export 'src/parts/code_block.dart';
export 'src/parts/confirm.dart';
export 'src/parts/counter.dart';
export 'src/parts/follow_end.dart';
export 'src/parts/image_viewer.dart';
export 'src/parts/mentions.dart';
export 'src/parts/sound_bars.dart';
export 'src/parts/swap.dart';
export 'src/parts/work_mark.dart';
