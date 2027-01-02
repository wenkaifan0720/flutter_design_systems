/// Studio: components that look like recording equipment, with brushed metal,
/// glass displays and buttons with a light. Light mode is a bright room, dark
/// mode a dim one.
///
/// Put [StudioHost] in the `builder:` of an app; it brings the theme, the
/// toasts and the background. Use [StudioTheme] for the theme alone. For
/// Studio's page transitions, give the app's `ThemeData`
/// [studioPageTransitions], or open pages with [StudioPage] and
/// [StudioSheetPage].
library;

// The glyphs Studio draws with, so an app's own glyphs match them.
export 'package:lucide_icons_flutter/lucide_icons.dart' show LucideIcons;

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
        RawDataGridCell,
        RawDataGridChange,
        RawDataGridColumn,
        RawDataGridController,
        RawDataGridGroup,
        RawDataGridPin,
        RawDataGridRange,
        RawDataGridRequest,
        RawDataGridResponse,
        RawDataGridSaved,
        RawDataTableController,
        RawFormField,
        RawGlyph,
        RawGlyphs,
        RawListController,
        RawMoney,
        RawMotion,
        RawMotionMode,
        RawMotionScope,
        RawNamedPalette,
        RawOtpController,
        RawSliverList,
        RawSortDirection,
        RawSpringMotion,
        RawTableLayout,
        RawTapTargetScope,
        RawTapTargets,
        RawTextField,
        RawThemeExtension,
        RawThemeExtensions,
        RawTimeOfDay,
        RawToastController,
        RawTypeface,
        RawWidgetsLocalizations;

export 'studio/actions.dart';
export 'studio/animated_rows.dart';
export 'studio/app.dart';
export 'studio/arriving_text.dart';
export 'studio/board.dart';
export 'studio/button.dart' hide studioHasFace;
export 'studio/charts.dart';
export 'studio/contents.dart';
export 'studio/counter.dart';
export 'studio/data_grid.dart';
export 'studio/data_views.dart';
export 'studio/stat_message.dart';
export 'studio/choices.dart';
export 'studio/code_block.dart';
export 'studio/collections.dart';
export 'studio/component_themes.dart';
export 'studio/confirm.dart';
export 'studio/controls.dart' hide studioPartLight;
export 'studio/device.dart';
export 'studio/editing.dart';
export 'studio/display.dart';
export 'studio/entry.dart';
export 'studio/feedback.dart';
export 'studio/fieldset.dart';
export 'studio/follow_end.dart';
export 'studio/fonts.dart';
export 'studio/form.dart';
export 'studio/glyphs.dart';
export 'studio/image_viewer.dart';
export 'studio/lettering.dart';
export 'studio/lists.dart';
export 'studio/mentions.dart';
export 'studio/menu.dart';
export 'studio/navigation.dart';
export 'studio/overlays.dart';
export 'studio/panel.dart';
export 'studio/pickers.dart';
export 'studio/popovers.dart';
export 'studio/select.dart'
    hide StudioListBezel, StudioMenuEntry, StudioMenuList, StudioMenuRow;
export 'studio/signature.dart';
export 'studio/sound_bars.dart';
export 'studio/surface.dart'
    hide
        StudioDecorationPainter,
        StudioFlush,
        paintStudioDecoration,
        paintStudioFocusLight;
export 'studio/swap.dart';
export 'studio/text_field.dart' hide StudioFieldLabel, StudioFieldMessage;
export 'studio/theme.dart';
export 'studio/tour.dart';
export 'studio/transitions.dart';
export 'studio/wayfinding.dart';
export 'studio/words.dart';
export 'studio/work_mark.dart';
