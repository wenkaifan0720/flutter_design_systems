/// Gloss's own words, the few that ui_core's RawWidgetsLocalizations has no
/// entry for. English by default; an app in another language gives its own
/// through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';

/// The strings Gloss's parts say that ui_core's `RawWidgetsLocalizations`
/// does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<GlossLocalizations>` in
/// its `localizationsDelegates`; with none, Gloss says these in English.
///
/// ```dart
/// Text(GlossLocalizations.of(context).chooseFilesLabel)
/// ```
@immutable
class GlossLocalizations {
  /// English.
  const GlossLocalizations();

  /// The app's [GlossLocalizations] for [context]'s locale, else English.
  static GlossLocalizations of(BuildContext context) =>
      Localizations.of<GlossLocalizations>(context, GlossLocalizations) ??
      const GlossLocalizations();

  /// A file drop's key that opens the platform's picker, when the app gives
  /// none (English: Choose files).
  String get chooseFilesLabel => 'Choose files';
}
