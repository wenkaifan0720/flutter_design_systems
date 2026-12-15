/// Keycap's own words, the few that ui_core's RawWidgetsLocalizations has no
/// entry for. English by default; an app in another language gives its own
/// through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';

/// The strings Keycap's parts say that ui_core's `RawWidgetsLocalizations`
/// does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<KeycapLocalizations>` in
/// its `localizationsDelegates`. With none, Keycap says these in English, and
/// in another language leaves a data table row's box without a name of its
/// own (its row's name, when the table gives one).
///
/// ```dart
/// Text(KeycapLocalizations.of(context).chooseFileLabel)
/// ```
@immutable
class KeycapLocalizations {
  /// English.
  const KeycapLocalizations();

  /// The app's [KeycapLocalizations] for [context]'s locale, else English;
  /// in another language with none of the app's, English but for a row's
  /// box.
  static KeycapLocalizations of(BuildContext context) =>
      Localizations.of<KeycapLocalizations>(context, KeycapLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const KeycapLocalizations()
          : const _KeycapLocalizationsShared());

  /// A timeline entry that is done (English: done).
  String get doneLabel => 'done';

  /// A timeline entry under way (English: under way).
  String get underWayLabel => 'under way';

  /// A timeline entry still to come (English: to come).
  String get toComeLabel => 'to come';

  /// A drop zone's key that opens the platform's picker, when the app gives
  /// none (English: Choose a file).
  String get chooseFileLabel => 'Choose a file';

  /// A data table row's box: [row] is the row's name, or null (English:
  /// Select row, Select Basil); null names the box by nothing of its own.
  String? selectRowLabel(String? row) =>
      row == null ? 'Select row' : 'Select $row';
}

// Keycap's words in another language when the app gives none: English, but
// a row's box is named by its row alone, as before ui_core has a word for it.
class _KeycapLocalizationsShared extends KeycapLocalizations {
  const _KeycapLocalizationsShared();

  @override
  String? selectRowLabel(String? row) => row;
}
