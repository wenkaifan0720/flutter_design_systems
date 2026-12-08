/// What the look carries from elsewhere: Lucide's glyphs on their 300 cut,
/// and Flutter's widgets words in the direction of the app's language.
library;

import 'package:flutter/widgets.dart';

import '../internal/lucide_cut.g.dart';
import '../internal/widgets_words.dart';

/// [icon] on Lucide's 300 cut, mirrored where the glyph mirrors; null when
/// the cut has no such glyph.
IconData? minimalLucideCutOf(IconData icon) => (icon.matchTextDirection
    ? minimalLucideCutMirrored
    : minimalLucideCut)[icon.codePoint];

/// Flutter's widgets localizations for any locale, for MinimalApp to give
/// after the app's own: English words, read in the direction of the locale's
/// language (right to left in Arabic, Persian, Hebrew, Pashto and Urdu).
LocalizationsDelegate<WidgetsLocalizations>
get minimalWidgetsLocalizationsDelegate => minimalWidgetsWords;
