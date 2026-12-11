/// Material 3 Expressive for Flutter: Material's newest look, ported from
/// Jetpack Compose's material3 1.5.0 (its tokens, motion springs,
/// shape library and components). The one import an app needs.
///
/// It exports the host every app mounts ([ExpressiveHost]), the theme
/// ([ExpressiveTheme], [ExpressiveThemeData]), one library per foundation
/// (colour, type, shape, motion, spacing, icons, elevation, interaction
/// states) and every component.
///
/// The parts library (`material_expressive_parts.dart`), for a component
/// file copied out of the package to change, also exports what the
/// components are built from, among it the generated token classes. Those
/// keep Compose's names (`ExpressiveButtonSmallTokens`, `ExpressiveAlertDialogBehavior`, …):
/// they are generated from Compose's source, the docs cite them by those
/// names, and a value checked against Compose is found by the same name
/// there.
library;

// ui_core's value types the look's API takes or gives, and the scopes an app
// sets them with; the parts library exports the rest of ui_core.
export 'package:ui_core/ui_core.dart'
    show RawBranchBackBehavior, RawNavigationMode, RawWindowSizeClass;
export 'package:ui_core/ui_core.dart' show RawChartInteraction;
export 'package:ui_core/ui_core.dart' show RawForm, RawFormState;
export 'package:ui_core/ui_core.dart' show RawGlyph, RawGlyphs;
export 'package:ui_core/ui_core.dart'
    show RawMotion, RawMotionMode, RawMotionScope, RawSpringMotion;
export 'package:ui_core/ui_core.dart' show RawNamedPalette;
export 'package:ui_core/ui_core.dart'
    show RawCornerStyle, RawCorners, RawShapeRanges, RawShapeScheme;
export 'package:ui_core/ui_core.dart' show RawSheetEdge;
export 'package:ui_core/ui_core.dart' show RawTapTargetScope, RawTapTargets;
export 'package:ui_core/ui_core.dart'
    show RawThemeExtension, RawThemeExtensions;
export 'package:ui_core/ui_core.dart' show RawTypeface, RawTypefaceScope;

export 'material_expressive/app.dart';
export 'material_expressive/chrome_metrics.dart';
export 'material_expressive/color.dart';
export 'material_expressive/component_themes.dart'
    hide expressiveComponentStates;
export 'material_expressive/components/app_bar.dart';
export 'material_expressive/components/app_shell.dart';
export 'material_expressive/components/badge.dart';
export 'material_expressive/components/buttons.dart';
export 'material_expressive/components/cards.dart';
export 'material_expressive/components/carousel.dart';
export 'material_expressive/components/chart.dart' hide expressiveSparseTicks;
export 'material_expressive/components/data_views.dart';
export 'material_expressive/components/chips.dart';
export 'material_expressive/components/choice.dart';
export 'material_expressive/components/color_picker.dart';
export 'material_expressive/components/content.dart';
export 'material_expressive/components/data_table.dart';
export 'material_expressive/components/display.dart';
export 'material_expressive/components/fab.dart';
export 'material_expressive/components/feedback.dart';
export 'material_expressive/components/file_input.dart';
export 'material_expressive/components/fieldset.dart';
export 'material_expressive/components/form.dart';
export 'material_expressive/components/host.dart';
export 'material_expressive/components/icon_buttons.dart';
export 'material_expressive/components/lists.dart';
export 'material_expressive/components/loading.dart';
export 'material_expressive/components/media.dart';
export 'material_expressive/components/menus.dart';
export 'material_expressive/components/nav.dart';
export 'material_expressive/components/overlays.dart' hide expressiveSettleTime;
export 'material_expressive/components/page.dart';
export 'material_expressive/components/page_transitions.dart';
export 'material_expressive/components/panes.dart';
export 'material_expressive/components/pickers.dart';
export 'material_expressive/components/progress.dart';
export 'material_expressive/components/screen.dart';
export 'material_expressive/components/select.dart';
export 'material_expressive/components/selection.dart';
export 'material_expressive/components/sheet.dart'
    hide expressiveSheetPageRoute;
export 'material_expressive/components/sheet_page.dart';
export 'material_expressive/components/shell_insets.dart';
export 'material_expressive/components/sliders.dart';
export 'material_expressive/components/splash.dart';
export 'material_expressive/components/split_button.dart';
export 'material_expressive/components/table.dart';
export 'material_expressive/components/text_editing.dart';
export 'material_expressive/components/text_fields.dart';
export 'material_expressive/components/toast.dart';
export 'material_expressive/components/toolbar.dart';
export 'material_expressive/components/tour.dart';
export 'material_expressive/components/wayfinding.dart';
export 'material_expressive/contrast.dart';
export 'material_expressive/elevation.dart';
export 'material_expressive/fonts.dart';
export 'material_expressive/glyphs.dart';
export 'material_expressive/icons.dart';
export 'material_expressive/motion.dart';
export 'material_expressive/palette_swatch.dart';
export 'material_expressive/shape.dart' hide expressiveLibraryShapeCubics;
export 'material_expressive/spacing.dart';
export 'material_expressive/states.dart';
export 'material_expressive/styling.dart';
export 'material_expressive/strings.dart';
export 'material_expressive/theme.dart';
export 'material_expressive/type.dart';
