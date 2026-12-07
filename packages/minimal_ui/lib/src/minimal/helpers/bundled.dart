/// What the look carries from elsewhere: Lucide's glyphs on their 300 cut,
/// and Material's and Cupertino's localizations for an app that gives none.
library;

import 'package:flutter/widgets.dart';

import '../internal/lucide_cut.g.dart';
import '../internal/platform_words.dart';

/// [icon] on Lucide's 300 cut, mirrored where the glyph mirrors; null when
/// the cut has no such glyph.
IconData? minimalLucideCutOf(IconData icon) => (icon.matchTextDirection
    ? minimalLucideCutMirrored
    : minimalLucideCut)[icon.codePoint];

/// Flutter's widgets localizations for the app's locale (its reading
/// direction), for MinimalApp to give after the app's own.
LocalizationsDelegate<WidgetsLocalizations>
get minimalWidgetsLocalizationsDelegate => minimalWidgetsWords;

/// The Material and Cupertino localizations [context] lacks, for the
/// machinery under the look (an editable, its text menu, a route): the
/// look's own, where the app gives none.
@Deprecated(
  'MinimalApp and MinimalTheme install the localizations Minimal\'s parts need; an app\'s own Material and Cupertino '
  'widgets take flutter_localizations\' delegates. This was deprecated in minimal_ui 4.1.0 and goes in 5.0.',
)
List<LocalizationsDelegate<Object?>> minimalMissingWords(
  BuildContext context,
) => minimalMissingPlatformWords(context);

/// Flutter's widgets localizations for the app's locale; the same as
/// [minimalWidgetsLocalizationsDelegate].
@Deprecated(
  'Use minimalWidgetsLocalizationsDelegate. This was deprecated in minimal_ui 4.1.0.',
)
LocalizationsDelegate<WidgetsLocalizations> get minimalDirectionWords =>
    minimalWidgetsLocalizationsDelegate;
