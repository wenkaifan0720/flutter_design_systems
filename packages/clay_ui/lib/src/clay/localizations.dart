/// Clay's own words, the few that ui_core's RawWidgetsLocalizations has no
/// entry for. English by default; an app in another language gives its own
/// through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';

/// The strings Clay's parts speak that the platform does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<ClayLocalizations>`
/// in its `localizationsDelegates`; with none, Clay speaks English.
///
/// ```dart
/// Text(ClayLocalizations.of(context).chooseFilesLabel)
/// ```
@immutable
class ClayLocalizations {
  /// English.
  const ClayLocalizations();

  /// The app's [ClayLocalizations] for [context]'s locale, else English.
  static ClayLocalizations of(BuildContext context) =>
      Localizations.of<ClayLocalizations>(context, ClayLocalizations) ??
      const ClayLocalizations();

  /// A file tray's key that opens the platform's picker (English: Choose
  /// files).
  String get chooseFilesLabel => 'Choose files';

  /// An app shell's act when the app gives it no words (English: New).
  String get newActionLabel => 'New';
}
