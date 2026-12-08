/// What the look carries from elsewhere: Lucide's glyphs on their 300 cut,
/// and Flutter's widgets words in the app's language.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/lucide_cut.g.dart';

/// [icon] on Lucide's 300 cut, mirrored where the glyph mirrors; null when
/// the cut has no such glyph.
IconData? minimalLucideCutOf(IconData icon) => (icon.matchTextDirection
    ? minimalLucideCutMirrored
    : minimalLucideCut)[icon.codePoint];

/// Flutter's widgets localizations in ui_core's languages, read in the
/// direction of the app's language: ui_core's
/// [RawWidgetsLocalizations.widgetsDelegate], which [MinimalApp] gives after
/// the app's own delegates.
@Deprecated(
  'Use RawWidgetsLocalizations.widgetsDelegate. This was deprecated in minimal_ui 5.0.0.',
)
LocalizationsDelegate<WidgetsLocalizations>
get minimalWidgetsLocalizationsDelegate =>
    RawWidgetsLocalizations.widgetsDelegate;
