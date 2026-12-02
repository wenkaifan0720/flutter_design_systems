/// What the look carries from elsewhere: Lucide's glyphs on their 300 cut,
/// and Material's and Cupertino's words for an app that gives none.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';

import '../internal/lucide_cut.g.dart';
import '../internal/platform_words.dart';

/// [icon] on Lucide's 300 cut, mirrored where the glyph mirrors; null when
/// the cut has no such glyph.
IconData? minimalLucideCutOf(IconData icon) => (icon.matchTextDirection
    ? minimalLucideCutMirrored
    : minimalLucideCut)[icon.codePoint];

/// Flutter's widgets words for the app's locale (its reading direction), for
/// MinimalApp to give after the app's own.
LocalizationsDelegate<WidgetsLocalizations> get minimalDirectionWords =>
    minimalWidgetsWords;

/// The Material and Cupertino words [context] lacks, for the machinery under
/// the look (an editable, its text menu, a route): the look's own, where the
/// app gives none.
List<LocalizationsDelegate<Object?>> minimalMissingWords(
  BuildContext context,
) => [
  if (Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) ==
      null)
    minimalMaterialWords,
  if (Localizations.of<CupertinoLocalizations>(
        context,
        CupertinoLocalizations,
      ) ==
      null)
    minimalCupertinoWords,
];
