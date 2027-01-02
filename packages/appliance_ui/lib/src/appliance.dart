/// Appliance: components that look like a household appliance, of warm white
/// plastic (dark grey in dark mode), with buttons that go down, small lights
/// and one orange accent colour.
///
/// Put [ApplianceHost] in the `builder:` of an app, or use [ApplianceApp]; both
/// bring the theme and the toasts. A page is an [ApplianceScreen], or an
/// [ApplianceScaffold] with navigation, with its content on an [AppliancePanel]
/// or in an [ApplianceListGroup].
library;

// The glyphs Appliance draws with, so an app's own glyphs match them.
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
        RawDensity,
        RawFormField,
        RawGlyph,
        RawGlyphs,
        RawHct,
        RawInputDecorator,
        RawListController,
        RawMotion,
        RawMotionMode,
        RawMotionScope,
        RawNamedPalette,
        RawOtpController,
        RawPopoverSide,
        RawSheetEdge,
        RawSliverList,
        RawTapTargetScope,
        RawTapTargets,
        RawTextField,
        RawTimeOfDay,
        RawToastController,
        RawTypeface,
        RawWidgetsLocalizations;

export 'appliance/actions.dart' hide applianceKeyDecoration;
export 'appliance/animated_rows.dart';
export 'appliance/app.dart';
export 'appliance/arriving_text.dart';
export 'appliance/board.dart';
export 'appliance/button.dart' hide applianceHasFace;
export 'appliance/charts.dart';
export 'appliance/chat.dart';
export 'appliance/choices.dart';
export 'appliance/code_block.dart';
export 'appliance/confirm.dart';
export 'appliance/containers.dart';
export 'appliance/contents.dart';
export 'appliance/counter.dart';
export 'appliance/date_time_picker.dart';
export 'appliance/dates.dart';
export 'appliance/device.dart';
export 'appliance/dial_picker.dart';
export 'appliance/display.dart';
export 'appliance/feedback.dart';
export 'appliance/finish.dart';
export 'appliance/fields.dart';
export 'appliance/follow_end.dart';
export 'appliance/fonts.dart' hide applianceRegisteredFamily;
export 'appliance/form.dart';
export 'appliance/gauge.dart';
export 'appliance/heatmap.dart';
export 'appliance/image_viewer.dart';
export 'appliance/lists.dart' hide ApplianceChevronPainter;
export 'appliance/material.dart'
    hide applianceFocusLight, paintApplianceSurface;
export 'appliance/mentions.dart';
export 'appliance/menus.dart';
export 'appliance/merge.dart';
export 'appliance/shared/corners.dart' show ApplianceNest, ApplianceNested;
export 'appliance/navigation.dart';
export 'appliance/overlays.dart';
export 'appliance/page_transitions.dart';
export 'appliance/localizations.dart';
export 'appliance/palette_swatch.dart';
export 'appliance/pickers.dart';
export 'appliance/popovers.dart';
export 'appliance/ruler_picker.dart';
export 'appliance/scatter.dart';
export 'appliance/select.dart';
export 'appliance/sliders.dart';
export 'appliance/sound_bars.dart';
export 'appliance/stat.dart';
export 'appliance/swap.dart';
export 'appliance/text_field.dart';
export 'appliance/text_selection.dart';
export 'appliance/theme.dart';
export 'appliance/wayfinding.dart';
export 'appliance/work_mark.dart';
