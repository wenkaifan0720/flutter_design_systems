/// Pixel's own words, the few that ui_core's RawWidgetsLocalizations has no
/// entry for, and one it has. English by default; an app in another language
/// gives its own through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The strings Pixel's parts say on their own.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<PixelLocalizations>` in
/// its `localizationsDelegates`. With none, Pixel says these in English, and
/// in another language says ui_core's word where ui_core has one (a data
/// table's Select all: Alle auswählen in German).
///
/// ```dart
/// Text(PixelLocalizations.of(context).playLabel)
/// ```
@immutable
class PixelLocalizations {
  /// English.
  const PixelLocalizations();

  /// The app's [PixelLocalizations] for [context]'s locale, else English,
  /// with ui_core's words where it has them in another language.
  static PixelLocalizations of(BuildContext context) =>
      Localizations.of<PixelLocalizations>(context, PixelLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const PixelLocalizations()
          : _PixelLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// A carousel's key that starts it turning (English: Play).
  String get playLabel => 'Play';

  /// A carousel's key that stops it turning (English: Pause).
  String get pauseLabel => 'Pause';

  /// A data table's box that selects every row (English: Select all).
  String get selectAllLabel => 'Select all';
}

// Pixel's words in another language when the app gives none: ui_core's where
// it has the word, English where it has none.
class _PixelLocalizationsShared extends PixelLocalizations {
  const _PixelLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get selectAllLabel => _shared.selectAllButtonLabel;
}
