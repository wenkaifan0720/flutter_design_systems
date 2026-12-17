/// Flutter controls drawn as projected light: one hue rising from each
/// part's emitter (its own bottom edge), lit edges over faint planes, a fine scan raster, and words solid
/// and crisp above it, by night or by day.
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
        RawBranchBackBehavior,
        RawChatMessage,
        RawGlyph,
        RawGlyphs,
        RawMenuEntry,
        RawMotion,
        RawNavigationDetails,
        RawNavigationMode,
        RawNavigationModeForWidth,
        RawOtpController,
        RawOverlayAnchor,
        RawPopoverSide,
        RawSheetEdge,
        RawStyle,
        RawTapTargets,
        RawTextSelectionMenuDetails,
        RawThemeExtensions,
        RawToolbarOverflowBuilder,
        RawTypeface;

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
