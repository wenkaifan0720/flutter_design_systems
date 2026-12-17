/// Appliance: a calm household device. Matte warm-white moulded plastic (a
/// warm grey in dark mode) in three depths under one light from the top, crisp
/// parting lines, one signal orange, lamps that say what is on, and
/// mechanical selectors: keys that latch, slide switches, a slide selector.
///
/// Install it once in the app's `builder:` ([ApplianceHost], or
/// [ApplianceTheme] with [ApplianceToaster]); pages stand in
/// [ApplianceScreen] or [ApplianceScaffold]; their content stands on
/// faceplates ([AppliancePanel], [ApplianceListGroup]).
library;

// The glyphs Appliance draws with, so an app's own glyphs match them.
export 'package:lucide_icons_flutter/lucide_icons.dart' show LucideIcons;

export 'appliance/actions.dart' hide applianceKeyDecoration;
export 'appliance/app.dart';
export 'appliance/button.dart';
export 'appliance/charts.dart';
export 'appliance/chat.dart';
export 'appliance/choices.dart';
export 'appliance/containers.dart';
export 'appliance/date_time_picker.dart';
export 'appliance/dates.dart';
export 'appliance/dial_picker.dart';
export 'appliance/display.dart';
export 'appliance/feedback.dart';
export 'appliance/finish.dart';
export 'appliance/fields.dart';
export 'appliance/fonts.dart' hide applianceRegisteredFamily;
export 'appliance/form.dart';
export 'appliance/gauge.dart';
export 'appliance/heatmap.dart';
export 'appliance/lists.dart' hide ApplianceChevronPainter;
export 'appliance/material.dart'
    hide applianceFocusLight, paintApplianceSurface;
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
export 'appliance/stat.dart';
export 'appliance/text_field.dart';
export 'appliance/text_selection.dart';
export 'appliance/theme.dart';
export 'appliance/wayfinding.dart';
