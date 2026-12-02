/// Studio: an app as a well-made piece of studio equipment. Brushed anodised
/// panels with machined edges, recessed glass displays, backlit keys with an
/// indicator light, faders, knobs, toggles and segment meters, under one
/// light from the top, by day in a bright room and by night in low light.
///
/// Install [StudioTheme] once in an app's `builder:` (or [StudioHost],
/// which adds the toasts and the chassis); give the app's own `ThemeData`
/// [studioPageTransitions], or route its pages with [StudioPage] and
/// [StudioSheetPage].
library;

export 'package:flutter/services.dart'
    show
        SmartDashesType,
        SmartQuotesType,
        TextCapitalization,
        TextInputAction,
        TextInputType;
export 'package:flutter/widgets.dart';
export 'package:ui_core/ui_core.dart';

export 'src/studio.dart';
