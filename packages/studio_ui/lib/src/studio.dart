/// Studio: an app as a well-made piece of studio equipment. Brushed anodised
/// panels with machined edges, recessed glass displays, backlit keys with an
/// indicator light, faders, knobs, toggles and segment meters, under one
/// light from the top: light mode is a bright room, dark mode low light.
///
/// Install [StudioTheme] once in an app's `builder:` (or [StudioHost],
/// which adds the toasts and the chassis); give the app's own `ThemeData`
/// [studioPageTransitions], or route its pages with [StudioPage] and
/// [StudioSheetPage].
library;

// The glyphs Studio draws with, so an app's own glyphs match them.
export 'package:lucide_icons_flutter/lucide_icons.dart' show LucideIcons;

export 'studio/actions.dart';
export 'studio/app.dart';
export 'studio/button.dart';
export 'studio/charts.dart';
export 'studio/data_views.dart';
export 'studio/stat_message.dart';
export 'studio/choices.dart';
export 'studio/collections.dart';
export 'studio/component_themes.dart';
export 'studio/controls.dart';
export 'studio/editing.dart';
export 'studio/display.dart';
export 'studio/entry.dart';
export 'studio/feedback.dart';
export 'studio/fieldset.dart';
export 'studio/fonts.dart';
export 'studio/form.dart';
export 'studio/glyphs.dart';
export 'studio/lettering.dart';
export 'studio/lists.dart';
export 'studio/menu.dart';
export 'studio/navigation.dart';
export 'studio/overlays.dart';
export 'studio/panel.dart';
export 'studio/pickers.dart';
export 'studio/popovers.dart';
export 'studio/select.dart'
    hide StudioListBezel, StudioMenuEntry, StudioMenuList, StudioMenuRow;
export 'studio/signature.dart';
export 'studio/surface.dart'
    hide StudioDecorationPainter, paintStudioDecoration, paintStudioFocusLight;
export 'studio/text_field.dart' hide StudioFieldLabel, StudioFieldMessage;
export 'studio/theme.dart';
export 'studio/tour.dart';
export 'studio/transitions.dart';
export 'studio/wayfinding.dart';
export 'studio/words.dart';
